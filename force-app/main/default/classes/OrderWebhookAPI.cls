@RestResource(urlMapping='/v1/orders/submit/*')
global with sharing class OrderWebhookAPI {

    @HttpPost
    global static void handleIncomingOrder() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        // 1. Extract raw key from header or JSON body
        String rawKey = req.headers.get('X-Idempotency-Key');
        if (String.isBlank(rawKey)) {
            rawKey = req.headers.get('x-idempotency-key');
        }

        String requestBody = req.requestBody != null ? req.requestBody.toString() : '';
        if (String.isBlank(rawKey) && String.isNotBlank(requestBody)) {
            try {
                Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
                if (bodyMap.containsKey('idempotencyKey')) {
                    rawKey = (String) bodyMap.get('idempotencyKey');
                }
            } catch (Exception e) {
                // Ignore JSON parse errors
            }
        }

        if (String.isBlank(rawKey)) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('{"status": "error", "message": "Missing X-Idempotency-Key"}');
            return;
        }

        // 2. Sanitize key for Platform Cache (Must be strictly alphanumeric)
        String cacheKey = rawKey.replaceAll('[^a-zA-Z0-9]', '');

        // 3. Fast-path check via Platform Cache
        Cache.OrgPartition orgPart = Cache.Org.getPartition('local.OrderCache');
        if (orgPart.contains(cacheKey)) {
            res.statusCode = 200;
            res.responseBody = Blob.valueOf('{"status": "ignored", "message": "Duplicate transaction detected in cache"}');
            return;
        }

        // 4. DB check using original raw key
        List<Webhook_Receipt__c> existingKeys = [
            SELECT Id FROM Webhook_Receipt__c 
            WHERE Idempotency_Key__c = :rawKey 
            LIMIT 1
        ];

        if (!existingKeys.isEmpty()) {
            orgPart.put(cacheKey, 'PROCESSED', 86400); 
            res.statusCode = 200;
            res.responseBody = Blob.valueOf('{"status": "ignored", "message": "Duplicate transaction detected in DB"}');
            return;
        }

        try {
            Webhook_Receipt__c receipt = new Webhook_Receipt__c(
                Idempotency_Key__c = rawKey,
                Processed_At__c = System.now(),
                Source__c = 'OrderWebhookAPI'
            );
            insert receipt;
            orgPart.put(cacheKey, 'PROCESSING', 86400);

            Order_Submitted__e evt = new Order_Submitted__e(
                Idempotency_Key__c = rawKey,
                Payload__c = requestBody
            );
            EventBus.publish(evt);

            res.statusCode = 202;
            res.responseBody = Blob.valueOf('{"status": "accepted", "message": "Order accepted for processing"}');

        } catch (DmlException e) {
            res.statusCode = 200;
            res.responseBody = Blob.valueOf('{"status": "ignored", "message": "Duplicate event concurrency lock triggered"}');
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('{"status": "error", "message": "' + e.getMessage() + '"}');
        }
    }
}