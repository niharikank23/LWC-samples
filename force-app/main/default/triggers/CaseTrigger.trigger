trigger CaseTrigger on Case (before insert,after insert) {

// When a Case is created with:Priority = High automatically set:Escalated__c = true
// But only if the Case is associated with an Account whose: Customer_Type__c = 'Premium'

List<Case> ctoinsert = new List<Case>();

Set<id> aid = new Set<id>();





For(Account a : [select id,Customer_type__c from Account])
{
    if(a.Customer_Type__c == 'Premium')
    {
        aid.add(a.id);
    }
}

For(Case c : Trigger.new)
{
    if(c.Priority=='High' && aid.contains(c.AccountId))
    {
        c.Escalate__c=true;
        ctoinsert.add(c);
    }
    
}
    if(Trigger.IsInsert && Trigger.IsAfter)
    {
        Set<Id> casesToSync = new Set<Id>();

    for (Case c : Trigger.new) {
        casesToSync.add(c.Id);
    }

    if (!casesToSync.isEmpty() && !System.isFuture() && !System.isBatch()) {
        System.enqueueJob(new SAPCaseSyncQueueable(casesToSync, 0));
    }
    }

}