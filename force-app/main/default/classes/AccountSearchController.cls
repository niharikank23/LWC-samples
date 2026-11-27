public with sharing class AccountSearchController {
    
    // @AuraEnabled makes it visible to LWC
    // cacheable=true is REQUIRED for using the @wire service
    @AuraEnabled(cacheable=true)
    public static List<Account> searchAccounts(String searchTerm) {
        // Return an empty list if the search term is empty
        if (String.isBlank(searchTerm)) {
            return new List<Account>();
        }
        
        // Add wildcards for the SOQL LIKE operator
        String key = '%' + searchTerm + '%';
        
        // Query limits are good practice for performance
        return [
            SELECT Id, Name, Industry, Phone 
            FROM Account 
            WHERE Name LIKE :key 
            WITH SECURITY_ENFORCED
            LIMIT 10
        ];
    }
}