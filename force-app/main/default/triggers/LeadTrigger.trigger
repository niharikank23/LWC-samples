trigger LeadTrigger on Lead (before insert) {
    LeadRoutingService.routeLeads(Trigger.New);
}