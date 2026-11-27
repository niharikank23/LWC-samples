trigger EmailMessageTrigger on EmailMessage (after insert) {
	
    EmailMessageTriggerHandler.handleNewEmails(Trigger.new);
}