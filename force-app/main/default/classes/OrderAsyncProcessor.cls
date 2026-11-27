public class OrderAsyncProcessor implements Queueable, Database.AllowsCallouts {
    private String payload;
    private String stagingId;

    public OrderAsyncProcessor(String payload, String stagingId) {
        this.payload = payload;
        this.stagingId = stagingId;
    }

    public void execute(QueueableContext context) {
        // Attach Finalizer to capture system failures
        OrderProcessFinalizer finalizer = new OrderProcessFinalizer(stagingId);
        System.attachFinalizer(finalizer);

        // Check Circuit Breaker Status
        System_Control__mdt ctrl = System_Control__mdt.getInstance('Default_Setting');
        if (ctrl != null && ctrl.Circuit_Breaker_Tripped__c) {
            throw new CalloutException('Circuit Breaker is OPEN. Halting automated outbound steps.');
        }

        // Parse PayloadSafely
        Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(payload);
        String extId = data.containsKey('externalOrderId') ? (String) data.get('externalOrderId') : 'ORD-UNKNOWN';

        // 1. Create Account
        Account acc = new Account(Name = 'Customer ' + extId);
        insert acc;

        // 2. Create and Activate Contract (Required for Order creation)
        Contract ctr = new Contract(
            AccountId = acc.Id, 
            Status = 'Draft', 
            StartDate = Date.today(), 
            ContractTerm = 12
        );
        insert ctr;
        ctr.Status = 'Activated';
        update ctr;

        // 3. Fetch Standard Pricebook ID
        Id standardPricebookId;
        if (Test.isRunningTest()) {
            standardPricebookId = Test.getStandardPricebookId();
        } else {
            standardPricebookId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
        }

        // 4. Create Order with Required Status & Pricebook
        Order ord = new Order(
            AccountId = acc.Id,
            ContractId = ctr.Id,
            Pricebook2Id = standardPricebookId,
            EffectiveDate = Date.today(),
            Status = 'Draft'
        );
        insert ord;

        // 5. Update Staging Record Status
        if (String.isNotBlank(stagingId)) {
            Order_Staging__c staging = new Order_Staging__c(
                Id = stagingId,
                Status__c = 'Processed'
            );
            update staging;
        }
    }
}