public class EmailMessageTriggerHandler {

    public static void handleNewEmails(List<EmailMessage> emailList){
        Set<Id> caseIds = new Set<Id>();
        	
        system.debug('Trigger.new -- '+ emailList);
        
        for (EmailMessage em : emailList) {
            if (em.ParentId != null && String.valueOf(em.ParentId).startsWith('500')) {
                caseIds.add(em.ParentId);
            }
        }
        
        if (!caseIds.isEmpty()) {
        
            //Getting the Object record
            Case caseObj = [SELECT Id, Status FROM Case WHERE Id IN : caseIds];
            
            //Adding the conditions as per the business logic
            
            if(caseObj.Status == 'Need More Information' && caseObj.Status != 'In Progress') {

                //Change the Case fields
                caseObj.Status = 'In Progress';
            }
            
            //updating the case object
            update caseObj;
    	}
    }
}