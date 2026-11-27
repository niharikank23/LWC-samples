trigger FeedCommentTrigger on FeedComment (after insert) {

    Set<Id> caseIds = new Set<Id>();
	Id triggeredById; 
    
    for (FeedComment fi : Trigger.new) {
        // Check if the parent is a Case
        System.debug('fi -- ' + fi );
        if (fi.ParentId.getSObjectType() == Case.SObjectType) {
            //triggeredById = fi.CreatedById;
            caseIds.add(fi.ParentId);
        }
    }

    if (!caseIds.isEmpty()) {
        
        //Getting the Object record
        Case caseObj = [SELECT Id, Status FROM Case WHERE Id IN : caseIds];
        
        //Adding the conditions as per the business logic
        if(caseObj.Status != 'In Progress') {
            
            //Change the Case fields
            caseObj.Status = 'Working';
        }
        
        //updating the case object
        update caseObj;
    }
}