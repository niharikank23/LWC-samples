public with sharing class OpportunityKanbanController {
    
    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getOpportunities() {
        // Fetching open Opportunities. Limiting to 50 for performance in this example.
        return [
            SELECT Id, Name, Amount, StageName 
            FROM Opportunity 
            WHERE IsClosed = false 
            LIMIT 2
        ];
    }
}