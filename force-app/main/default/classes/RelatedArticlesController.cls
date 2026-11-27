public with sharing class RelatedArticlesController {

    // ─────────────────────────────────────────────────────────────────────────
    // Wrapper class returned to LWC
    // ─────────────────────────────────────────────────────────────────────────
    public class ArticleWrapper {
        @AuraEnabled public String articleId       { get; set; }
        @AuraEnabled public String title           { get; set; }
        @AuraEnabled public String summary         { get; set; }
        @AuraEnabled public String urlName         { get; set; }
        @AuraEnabled public String articleType     { get; set; }
        @AuraEnabled public String relationType    { get; set; } // 'Manual' | 'Category' | 'Topic' | 'Keyword'
        @AuraEnabled public Integer viewCount      { get; set; }
        @AuraEnabled public DateTime lastPublished { get; set; }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Main entry method called by the LWC
    // ─────────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static List<ArticleWrapper> getRelatedArticles(
        String recordId,
        Integer maxArticles,
        String language
    ) {
        if (String.isBlank(recordId)) {
            return new List<ArticleWrapper>();
        }

        if (maxArticles == null || maxArticles <= 0) {
            maxArticles = 5;
        }

        String versionId = resolveVersionId(recordId);
        if (String.isBlank(versionId)) {
            return new List<ArticleWrapper>();
        }

        String currentKnowledgeArticleId = resolveKnowledgeArticleId(recordId);
        if (String.isBlank(language)) {
            language = resolveLanguage(versionId);
        }

        // Collect results from all strategies, deduplicated
        Map<String, ArticleWrapper> resultMap = new Map<String, ArticleWrapper>();

        // Step 1 – Manually linked articles (highest priority)
        fetchManuallyLinked(versionId, language, resultMap);

        // Step 2 – Articles sharing the same Data Categories
        if (resultMap.size() < maxArticles) {
            fetchByDataCategory(versionId, language, resultMap);
        }

        // Step 3 – Articles sharing the same Topics
        if (resultMap.size() < maxArticles) {
            fetchByTopics(versionId, language, resultMap);
        }

        // Step 4 – Keyword / Title similarity fallback
        if (resultMap.size() < maxArticles) {
            fetchByKeyword(versionId, language, resultMap);
        }

        // Remove current article from results (safety guard)
        if (!String.isBlank(currentKnowledgeArticleId)) {
            resultMap.remove(currentKnowledgeArticleId);
        }

        // Sort: Manual first, then by viewCount desc, then by lastPublished desc
        List<ArticleWrapper> sorted = sortArticles(resultMap.values());

        // Trim to max
        if (sorted.size() > maxArticles) {
            sorted = trimList(sorted, maxArticles);
        }

        return sorted;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // STRATEGY 1 – Manually Linked Articles
    // ─────────────────────────────────────────────────────────────────────────
    private static void fetchManuallyLinked(
        String recordId,
        String language,
        Map<String, ArticleWrapper> resultMap
    ) {
        try {
            String query =
                'SELECT LinkedArticle.KnowledgeArticleId, ' +
                '       LinkedArticle.Title, ' +
                '       LinkedArticle.Summary, ' +
                '       LinkedArticle.UrlName ' +
                'FROM KnowledgeArticleVersionLinkedArticle ' +
                'WHERE KnowledgeArticleVersionId = :recordId ' +
                'AND   LinkedArticle.PublishStatus = \'Online\' ' +
                'AND   LinkedArticle.Language = :language ' +
                'WITH SECURITY_ENFORCED';
                
            List<SObject> links = Database.query(query);

            for (SObject link : links) {
                SObject linked = (SObject) link.getSObject('LinkedArticle');
                if (linked == null) continue;

                String artId = (String) linked.get('KnowledgeArticleId');
                if (resultMap.containsKey(artId)) continue;

                ArticleWrapper w     = new ArticleWrapper();
                w.articleId          = artId;
                w.title              = (String)   linked.get('Title');
                w.summary            = (String)   linked.get('Summary');
                w.urlName            = (String)   linked.get('UrlName');
                w.articleType        = null;
                w.relationType       = 'Manual';
                w.viewCount          = 0;
                w.lastPublished      = null;

                resultMap.put(artId, w);
            }
        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
    }

    // ─────────────────────────────────────────────────────────────────────────
    // STRATEGY 2 – Shared Data Categories
    // ─────────────────────────────────────────────────────────────────────────
    private static void fetchByDataCategory(
        String recordId,
        String language,
        Map<String, ArticleWrapper> resultMap
    ) {
        try {
            List<SObject> currentCategories = Database.query(
                'SELECT DataCategoryGroupName, DataCategoryName ' +
                'FROM DataCategorySelection ' +
                'WHERE ParentId = :recordId ' +
                'WITH SECURITY_ENFORCED'
            );
            if (currentCategories.isEmpty()) return;

            Set<String> categoryNames = new Set<String>();
            for (SObject dga : currentCategories) {
                categoryNames.add((String) dga.get('DataCategoryName'));
            }

            List<SObject> siblings = Database.query(
                'SELECT ParentId, DataCategoryName ' +
                'FROM DataCategorySelection ' +
                'WHERE DataCategoryName IN :categoryNames ' +
                'AND ParentId != :recordId ' +
                'WITH SECURITY_ENFORCED ' +
                'LIMIT 50'
            );
            if (siblings.isEmpty()) return;

            Set<Id> siblingIds = new Set<Id>();
            for (SObject s : siblings) {
                siblingIds.add((Id) s.get('ParentId'));
            }

            List<KnowledgeArticleVersion> articles = [
                SELECT KnowledgeArticleId, Title, Summary, UrlName, LastPublishedDate
                FROM   KnowledgeArticleVersion
                WHERE  Id IN :siblingIds
                AND    PublishStatus = 'Online'
                AND    Language      = :language
                WITH SECURITY_ENFORCED
                ORDER BY LastPublishedDate DESC
                LIMIT  20
            ];

            Set<String> knowledgeArticleIds = new Set<String>();
            for (KnowledgeArticleVersion kav : articles) {
                knowledgeArticleIds.add(kav.KnowledgeArticleId);
            }
            Map<String, Integer> viewCounts = getViewCounts(knowledgeArticleIds);

            for (KnowledgeArticleVersion kav : articles) {
                if (resultMap.containsKey(kav.KnowledgeArticleId)) continue;

                ArticleWrapper w = new ArticleWrapper();
                w.articleId      = kav.KnowledgeArticleId;
                w.title          = kav.Title;
                w.summary        = kav.Summary;
                w.urlName        = kav.UrlName;
                w.articleType    = null;
                w.relationType   = 'Category';
                w.viewCount      = viewCounts.containsKey(kav.KnowledgeArticleId) ? viewCounts.get(kav.KnowledgeArticleId) : 0;
                w.lastPublished  = kav.LastPublishedDate;

                resultMap.put(w.articleId, w);
            }

        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}

    }

    // ─────────────────────────────────────────────────────────────────────────
    // STRATEGY 3 – Shared Topics
    // ─────────────────────────────────────────────────────────────────────────
    private static void fetchByTopics(
        String recordId,
        String language,
        Map<String, ArticleWrapper> resultMap
    ) {
        try {
            List<TopicAssignment> currentTopics = [
                SELECT TopicId
                FROM   TopicAssignment
                WHERE  EntityId = :recordId
                WITH SECURITY_ENFORCED
            ];
            if (currentTopics.isEmpty()) return;

            Set<String> topicIds = new Set<String>();
            for (TopicAssignment ta : currentTopics) {
                topicIds.add(ta.TopicId);
            }

            List<TopicAssignment> siblingAssignments = [
                SELECT EntityId
                FROM   TopicAssignment
                WHERE  TopicId  IN :topicIds
                AND    EntityId != :recordId
                WITH SECURITY_ENFORCED
                LIMIT  50
            ];
            if (siblingAssignments.isEmpty()) return;

            Set<String> siblingIds = new Set<String>();
            for (TopicAssignment ta : siblingAssignments) {
                siblingIds.add(ta.EntityId);
            }

            List<KnowledgeArticleVersion> articles = [
                SELECT KnowledgeArticleId, Title, Summary, UrlName, LastPublishedDate
                FROM   KnowledgeArticleVersion
                WHERE  Id IN :siblingIds
                AND    PublishStatus = 'Online'
                AND    Language      = :language
                WITH SECURITY_ENFORCED
                ORDER BY LastPublishedDate DESC
                LIMIT  20
            ];

            Set<String> knowledgeArticleIds = new Set<String>();
            for (KnowledgeArticleVersion kav : articles) {
                knowledgeArticleIds.add(kav.KnowledgeArticleId);
            }
            Map<String, Integer> viewCounts = getViewCounts(knowledgeArticleIds);

            for (KnowledgeArticleVersion kav : articles) {
                if (resultMap.containsKey(kav.KnowledgeArticleId)) continue;

                ArticleWrapper w = new ArticleWrapper();
                w.articleId      = kav.KnowledgeArticleId;
                w.title          = kav.Title;
                w.summary        = kav.Summary;
                w.urlName        = kav.UrlName;
                w.articleType    = null;
                w.relationType   = 'Topic';
                w.viewCount      = viewCounts.containsKey(kav.KnowledgeArticleId) ? viewCounts.get(kav.KnowledgeArticleId) : 0;
                w.lastPublished  = kav.LastPublishedDate;

                resultMap.put(w.articleId, w);
            }

        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
    }

    // ─────────────────────────────────────────────────────────────────────────
    // STRATEGY 4 – Keyword / Title Similarity Fallback
    // ─────────────────────────────────────────────────────────────────────────
    private static void fetchByKeyword(
        String recordId,
        String language,
        Map<String, ArticleWrapper> resultMap
    ) {
        try {
            List<KnowledgeArticleVersion> current = [
                SELECT KnowledgeArticleId, Title
                FROM   KnowledgeArticleVersion
                WHERE  Id = :recordId
                AND    PublishStatus = 'Online'
                WITH SECURITY_ENFORCED
                LIMIT  1
            ];
            if (current.isEmpty()) return;

            String rawTitle = current[0].Title;
            String currentKnowledgeArticleId = current[0].KnowledgeArticleId;
            String keyword  = extractKeyword(rawTitle);

            if (String.isBlank(keyword)) return;

            String searchQuery =
                'FIND :keyword IN TITLE FIELDS RETURNING ' +
                'KnowledgeArticleVersion(' +
                '   KnowledgeArticleId, Title, Summary, UrlName, LastPublishedDate ' +
                '   WHERE PublishStatus = \'Online\' ' +
                '   AND   Language = \'' + String.escapeSingleQuotes(language) + '\'' +
                ') WITH SECURITY_ENFORCED';
                
            List<List<SObject>> searchResults = Search.query(searchQuery);

            if (searchResults.isEmpty() || searchResults[0].isEmpty()) return;

            Set<String> siblingIds = new Set<String>();
            List<KnowledgeArticleVersion> kavResults = (List<KnowledgeArticleVersion>) searchResults[0];

            for (KnowledgeArticleVersion kav : kavResults) {
                siblingIds.add(kav.KnowledgeArticleId);
            }

            Map<String, Integer> viewCounts = getViewCounts(siblingIds);

            for (KnowledgeArticleVersion kav : kavResults) {
                if (kav.KnowledgeArticleId == currentKnowledgeArticleId) continue;
                if (resultMap.containsKey(kav.KnowledgeArticleId))  continue;

                ArticleWrapper w = new ArticleWrapper();
                w.articleId      = kav.KnowledgeArticleId;
                w.title          = kav.Title;
                w.summary        = kav.Summary;
                w.urlName        = kav.UrlName;
                w.articleType    = null;
                w.relationType   = 'Keyword';
                w.viewCount      = viewCounts.containsKey(kav.KnowledgeArticleId) ? viewCounts.get(kav.KnowledgeArticleId) : 0;
                w.lastPublished  = kav.LastPublishedDate;

                resultMap.put(w.articleId, w);
            }

        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
    }

    private static String resolveVersionId(String recordId) {
        if (String.isBlank(recordId)) return null;
        try {
            List<KnowledgeArticleVersion> versions = [
                SELECT Id
                FROM   KnowledgeArticleVersion
                WHERE  Id = :recordId
                WITH SECURITY_ENFORCED
                LIMIT  1
            ];
            if (!versions.isEmpty()) {
                return versions[0].Id;
            }

            versions = [
                SELECT Id
                FROM   KnowledgeArticleVersion
                WHERE  KnowledgeArticleId = :recordId
                AND    PublishStatus = 'Online'
                WITH SECURITY_ENFORCED
                ORDER BY LastPublishedDate DESC
                LIMIT  1
            ];
            if (!versions.isEmpty()) {
                return versions[0].Id;
            }
        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
        return null;
    }

    private static String resolveKnowledgeArticleId(String recordId) {
        if (String.isBlank(recordId)) return null;
        try {
            List<KnowledgeArticleVersion> versions = [
                SELECT KnowledgeArticleId
                FROM   KnowledgeArticleVersion
                WHERE  Id = :recordId
                WITH SECURITY_ENFORCED
                LIMIT  1
            ];
            if (!versions.isEmpty()) {
                return versions[0].KnowledgeArticleId;
            }

            versions = [
                SELECT KnowledgeArticleId
                FROM   KnowledgeArticleVersion
                WHERE  KnowledgeArticleId = :recordId
                WITH SECURITY_ENFORCED
                LIMIT  1
            ];
            if (!versions.isEmpty()) {
                return versions[0].KnowledgeArticleId;
            }
        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
        return null;
    }

    private static String resolveLanguage(String versionId) {
        if (String.isBlank(versionId)) return null;
        try {
            List<KnowledgeArticleVersion> current = [
                SELECT Language
                FROM   KnowledgeArticleVersion
                WHERE  Id = :versionId
                WITH SECURITY_ENFORCED
                LIMIT  1
            ];
            if (!current.isEmpty()) {
                return current[0].Language;
            }
        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
        return null;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Helper – Get Article View Counts
    // ─────────────────────────────────────────────────────────────────────────
    private static Map<String, Integer> getViewCounts(Set<String> articleIds) {
        Map<String, Integer> viewMap = new Map<String, Integer>();
        try {
            List<KnowledgeArticleViewStat> stats = [
                SELECT ParentId, NormalizedScore
                FROM   KnowledgeArticleViewStat
                WHERE  ParentId IN :articleIds
                WITH SECURITY_ENFORCED
            ];
            for (KnowledgeArticleViewStat stat : stats) {
                viewMap.put(stat.ParentId, Integer.valueOf(stat.NormalizedScore));
            }
        } catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}
        return viewMap;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Helper – Extract primary keyword from article title
    // ─────────────────────────────────────────────────────────────────────────
    private static String extractKeyword(String title) {
        if (String.isBlank(title)) return '';
        Set<String> stopWords = new Set<String>{
            'a','an','the','and','or','but','in','on','at','to','for',
            'of','with','by','from','how','what','why','when','where',
            'is','are','was','were','be','been','being','have','has',
            'do','does','did','will','would','could','should','may','might'
        };
        String[] tokens = title.toLowerCase().replaceAll('[^a-z0-9 ]', '').split(' ');
        String best     = '';
        for (String token : tokens) {
            if (!stopWords.contains(token) && token.length() > best.length()) {
                best = token;
            }
        }
        return best;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Helper – Sort Articles
    // ─────────────────────────────────────────────────────────────────────────
    private static List<ArticleWrapper> sortArticles(List<ArticleWrapper> articles) {
        Map<String, Integer> typePriority = new Map<String, Integer>{
            'Manual'  => 1,
            'Category'=> 2,
            'Topic'   => 3,
            'Keyword' => 4
        };
        for (Integer i = 1; i < articles.size(); i++) {
            ArticleWrapper key = articles[i];
            Integer j          = i - 1;
            while (j >= 0 && compareArticles(articles[j], key, typePriority) > 0) {
                articles[j + 1] = articles[j];
                j--;
            }
            articles[j + 1] = key;
        }
        return articles;
    }

    private static Integer compareArticles(
        ArticleWrapper a,
        ArticleWrapper b,
        Map<String, Integer> typePriority
    ) {
        Integer pa = typePriority.containsKey(a.relationType) ? typePriority.get(a.relationType) : 99;
        Integer pb = typePriority.containsKey(b.relationType) ? typePriority.get(b.relationType) : 99;

        if (pa != pb) return pa - pb;

        Integer viewDiff = (b.viewCount != null ? b.viewCount : 0) - (a.viewCount != null ? a.viewCount : 0);
        if (viewDiff != 0) return viewDiff;

        if (a.lastPublished != null && b.lastPublished != null) {
            return b.lastPublished > a.lastPublished ? 1 : -1;
        }
        return 0;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Helper – Trim list to max size
    // ─────────────────────────────────────────────────────────────────────────
    private static List<ArticleWrapper> trimList(List<ArticleWrapper> src, Integer max) {
        List<ArticleWrapper> result = new List<ArticleWrapper>();
        for (Integer i = 0; i < max && i < src.size(); i++) {
            result.add(src[i]);
        }
        return result;
    }
}