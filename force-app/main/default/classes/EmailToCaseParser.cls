global class EmailToCaseParser implements Messaging.InboundEmailHandler {
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        
        try {
            Case newCase = new Case();
            newCase.Subject = email.subject;
            newCase.Description = email.plainTextBody;
            newCase.Origin = 'Email - Automated';

            // High priority parsing logic
            if (email.plainTextBody != null && email.plainTextBody.contains('CRITICAL')) {
                newCase.Priority = 'High';
                newCase.VIP_Customer__c = true;
            } else {
                newCase.Priority = 'Medium';
            }

            insert newCase;
            result.success = true;
        } catch (Exception e) {
            result.success = false;
            result.message = e.getMessage();
        }
        return result;
    }
}