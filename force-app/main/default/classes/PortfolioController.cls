public without sharing class PortfolioController {
    @AuraEnabled
    public static String createLead(String firstName, String lastName, String email, String message) {
        try {
            Lead newLead = new Lead(
                FirstName = firstName,
                LastName = lastName,
                Email = email,
                Company = 'Portfolio Visitor', // Required by standard Lead rules
                Description = message,
                LeadSource = 'Web'
            );
            insert newLead;
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}