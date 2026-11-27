trigger AccountTrigger on Account (after update) {

List<Contact> ctoupdate = new List<Contact>();
Set<id> accids = new Set<id>();
if(Trigger.isUpdate)
{
for(Account a : Trigger.new)
    {
        Account oldAccount = Trigger.Oldmap.get(a.id);

        if(a.Status__c=='Hot' && a.status__c!=oldaccount.status__c)
        {
            accids.add(a.id);
        }
    }
}

//select contacts from the accounts

for(Contact c : [Select id,name,Priority__c from Contact where Accountid IN : accids])
{
    if(c.Priority__c!=null)
    {
        c.Priority__c='High';
        ctoupdate.add(c);
    }
}

if(ctoupdate.size()>0)
Database.update(ctoupdate,false);
}