trigger OpportunityTrigger on Opportunity (after update) {

    if(Trigger.isafter && Trigger.isupdate){
        
        OpportunityTriggerHandler.activitiesAfterUpdate(Trigger.new);
    }
}