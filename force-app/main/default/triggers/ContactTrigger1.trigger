trigger ContactTrigger1 on Contact (before insert, after insert,before update,after update) {

    Set<id> accids = new Set<id>();
    
    
    if(Trigger.isInsert || Trigger.isUndelete)
    {
    for(Contact c : Trigger.new)
{
if(c.AccountId !=null)
accids.add(c.AccountId);
}
    }
    
    if(Trigger.isUpdate)
    {
    for(Contact c:Trigger.new)
    {
    if(c.AccountId!=null)
    accids.add(c.AccountId);
    
    Contact oldcontact = Trigger.OldMap.get(c.AccountId);
    
    if(oldcontact.AccountId!=null)
    accids.add(oldcontact.AccountId);
    }
    }
    
    if(Trigger.isDelete)
    {
    for(Contact c:Trigger.old)
    {
    if(c.AccountId!=null)
    accids.add(c.AccountId);
    }
    }
    
    
    List<Account> acctoadd = new List<Account>();
    Map<id,Decimal> mapofaccamt = new Map<id,Decimal>();

    for( AggregateResult agr : [SELECT AccountId, MAX(amt__c) maxa from Contact where AccountId IN :accids AND amt__c!=null GROUP BY AccountId ])
    {
        mapofaccamt.put((Id)agr.get('AccountId'),(Decimal)agr.get('maxa'));
    }



//to update the count of contacts to account
for(Account acc:[select Id,name,Count__c,maxamt__c,(select id from Contacts) from Account where id IN : accids])
{
acc.Count__c =acc.Contacts.size();
if(mapofaccamt.containskey(acc.Id))
acc.maxamt__c = mapofaccamt.get(acc.Id);
Acctoadd.add(acc);
}

//check for duplicate contacts
Map<ID,set<String>> mapofacccon = new Map<Id,Set<String>>();
List<Contact> contoinsert = new List<Contact>();
for(Account acc1 : [Select id,(Select Id,Email from Contacts where Email!=null) from Account where Id IN:accids] )
{
    Set<String> str = new Set<String>();
    for(Contact con :acc1.Contacts)
    {
        str.add(con.Email.toLowerCase());

    }
    mapofacccon.put((Id)acc1.id,str);
}
for(Contact c : Trigger.new)
{
    if(mapofacccon.containskey(c.Id))
    {
        if(mapofacccon.get(c.id).contains(c.Email))
        Continue;
        else{
       contoinsert.add(c);
    }
}

//insert contact
if(contoinsert.size()>0)
Database.insert(contoinsert,false);


//Update accounts
if(acctoadd.size()>0)
Database.update(acctoadd,false);

IF(Trigger.IsInsert || Trigger.IsUpdate)
{
    for(Contact c1 : Trigger.new)
    {
        Contact cold1 = Trigger.OldMap.get(c1.id);
        if(c1.email != cold1.email)
        {

        }
    }
}

}
}