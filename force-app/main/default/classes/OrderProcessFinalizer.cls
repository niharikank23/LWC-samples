public class OrderProcessFinalizer implements Finalizer {
    private String stagingId;

    public OrderProcessFinalizer(String stagingId) {
        this.stagingId = stagingId;
    }

    public void execute(FinalizerContext context) {
        String parentJobId = String.valueOf(context.getAsyncApexJobId());

        if (context.getResult() == ParentJobResult.SUCCESS) {
            System.debug('Queueable Job ' + parentJobId + ' finished successfully.');
        } else {
            System.debug('Queueable Job ' + parentJobId + ' failed with error: ' + context.getException());
            
            if (String.isNotBlank(stagingId)) {
                Order_Staging__c staging = [SELECT Id, Status__c, Error_Message__c, Retry_Count__c FROM Order_Staging__c WHERE Id = :stagingId LIMIT 1];
                staging.Status__c = 'Failed';
                staging.Error_Message__c = context.getException() != null ? context.getException().getMessage() : 'Unhandled System Error';
                update staging;
            }
        }
    }
}