public class CaseArchivalBatch implements Database.Batchable<sObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime thirtyDaysAgo = System.now().addDays(-30);
        return Database.getQueryLocator([
            SELECT Id, CaseNumber, Subject, Description, ClosedDate, Contact.Email, SAP_Case_ID__c 
            FROM Case 
            WHERE IsClosed = true AND ClosedDate <= :thirtyDaysAgo
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        List<Archived_Case__c> archivesToInsert = new List<Archived_Case__c>();

        for (Case c : scope) {
            archivesToInsert.add(new Archived_Case__c(
                Original_Case_Number__c = c.CaseNumber,
                Subject__c = c.Subject,
                Description__c = c.Description,
                Contact_Email__c = c.Contact != null ? c.Contact.Email : null,
                Closed_Date__c = c.ClosedDate,
                SAP_Case_ID__c = c.SAP_Case_ID__c
            ));
        }

        if (!archivesToInsert.isEmpty()) {
            Database.insert(archivesToInsert, false);
            Database.delete(scope, false);
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Case Archival Completed Successfully.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new CaseArchivalBatch(), 200);
    }
}