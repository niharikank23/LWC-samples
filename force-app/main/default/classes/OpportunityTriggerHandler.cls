public class OpportunityTriggerHandler {

    public static void activitiesAfterUpdate(List<Opportunity> opprRecords)
    {
        List<task> tasktoinsert = new List<task>();
        List<Id> oppids = new List<Id>();
        List<OpportunityTeamMember> otmtodelete = new List<OpportunityTeamMember>();
        
        for(Opportunity op : opprRecords){
            oppids.add(op.Id);
        }
        
        List<OpportunityTeamMember> otm = [Select id,OpportunityId  from OpportunityTeamMember where id IN:oppids];
        
        for(Opportunity op :opprRecords)
        {
			if(op.StageName == 'Closed Lost'){
                
                for(OpportunityTeamMember o : otm)
                {
                    
                    if(o.opportunityId==op.Id)
                    {
                        otmtodelete.add(o);
                    }
                }
            }
        }

   



        if(!otmtodelete.isEmpty())
        {
        delete otmtodelete;
        }

    }

    public static void stageUpdate(List<Opportunity> oppRec,Map<Id,Opportunity> OldOppRec)
    {
         List<Task> ttoinsert = new List<Task>();
        //Whenever Opportunity changes from:Prospecting → Closed Won create a Task for the Opportunity Owner. But don't create the Task again if the Opportunity is updated later.
        for(Opportunity o : oppRec)
        {
            Opportunity OldOpp = OldOppRec.get(o.Id);
            if(o.StageName=='Closed Won' && OldOpp.StageName=='Prospecting')
            {
                Task t = new Task();
                t.WhatId = o.Id;
                t.WhoId= o.OwnerId;
                ttoinsert.add(t);
            }
        }

        if(ttoinsert.size()>0)
        Database.insert(ttoinsert,false);

    }
}