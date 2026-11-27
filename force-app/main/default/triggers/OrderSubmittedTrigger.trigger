trigger OrderSubmittedTrigger on Order_Submitted__e (after insert) {
    List<Order_Staging__c> stagingsToInsert = new List<Order_Staging__c>();

    for (Order_Submitted__e evt : Trigger.New) {
        Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(evt.Payload__c);
        String extId = (String) data.get('externalOrderId');

        stagingsToInsert.add(new Order_Staging__c(
            External_Order_Id__c = extId,
            Payload__c = evt.Payload__c,
            Status__c = 'Pending'
        ));
    }

    if (!stagingsToInsert.isEmpty()) {
        insert stagingsToInsert;

        // Enqueue async processing for each staged order
        for (Order_Staging__c staging : stagingsToInsert) {
            System.enqueueJob(new OrderAsyncProcessor(staging.Payload__c, staging.Id));
        }
    }
}