public class UpdateOpportunity {

    public static void updateprofile(List<Id> oppid){
        
        for(Id opId :oppid){
            
            Opportunity o =[Select ID,Name,Amount,Profile__c from Opportunity where Id=:opId];
            
            if(o.Amount<10000){
        o.Profile__c='Low';
        
    }
    else if(o.Amount>10000 && o.Amount<50000){
        o.Profile__c='Medium';
        
    }
   else if(o.Amount>50000){
        o.Profile__c='High';
       
    }update o;
        }
    }
}