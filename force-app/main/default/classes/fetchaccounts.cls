public with sharing class fetchaccounts {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountList() {
        return [SELECT Id, Name, Industry, Type, Phone, AnnualRevenue FROM Account LIMIT 10];
    }
}