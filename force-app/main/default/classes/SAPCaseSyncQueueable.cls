public class SAPCaseSyncQueueable implements Queueable, Database.AllowsCallouts {
    private Set<Id> caseIds;
    private Integer retryCount;

    public SAPCaseSyncQueueable(Set<Id> caseIds, Integer retryCount) {
        this.caseIds = caseIds;
        this.retryCount = retryCount;
    }

    public void execute(QueueableContext context) {
        List<Case> casesToUpdate = new List<Case>();
        List<Case> casesForRetry = new List<Case>();

        List<Case> casesToSync = [
            SELECT Id, CaseNumber, Subject, Description, Priority 
            FROM Case 
            WHERE Id IN :caseIds
        ];

        for (Case c : casesToSync) {
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:SAP_Order_Service/api/cases');
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');

            Map<String, Object> payload = new Map<String, Object>{
                'sfCaseNumber' => c.CaseNumber,
                'subject' => c.Subject,
                'priority' => c.Priority,
                'description' => c.Description
            };
            request.setBody(JSON.serialize(payload));

            try {
                HttpResponse response = http.send(request);

                if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                    c.SAP_Sync_Status__c = 'Synced';
                    c.SAP_Case_ID__c = 'SAP-' + c.CaseNumber;
                    c.SAP_Sync_Error__c = '';
                } else {
                    c.SAP_Sync_Status__c = 'Failed';
                    c.SAP_Sync_Error__c = 'HTTP Error: ' + response.getStatusCode();
                    casesForRetry.add(c);
                }
            } catch (Exception e) {
                c.SAP_Sync_Status__c = 'Failed';
                c.SAP_Sync_Error__c = 'Exception: ' + e.getMessage();
                casesForRetry.add(c);
            }
            casesToUpdate.add(c);
        }

        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }

        // Retry logic: Attempt up to 3 times
        if (!casesForRetry.isEmpty() && retryCount < 3 && !Test.isRunningTest()) {
            Set<Id> retryIds = new Map<Id, Case>(casesForRetry).keySet();
            System.enqueueJob(new SAPCaseSyncQueueable(retryIds, retryCount + 1));
        }
    }
}