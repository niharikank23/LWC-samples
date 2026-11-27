public with sharing class LeadRoutingService {

    public static void routeLeads(List<Lead> newLeads) {
        Map<String, String> industryToQueueMap = new Map<String, String>();

        // Load rules dynamically
        for (Lead_Routing_Rule__mdt rule : Lead_Routing_Rule__mdt.getAll().values()) {
            industryToQueueMap.put(rule.Industry__c, rule.Target_Queue_Developer_Name__c);
        }

        // Fetch Queue IDs
        Set<String> queueNames = new Set<String>(industryToQueueMap.values());
        Map<String, Id> queueMap = new Map<String, Id>();
        for (Group g : [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName IN :queueNames]) {
            queueMap.put(g.DeveloperName, g.Id);
        }

        // Assign Leads
        for (Lead l : newLeads) {
            if (l.Industry != null && industryToQueueMap.containsKey(l.Industry)) {
                String queueDevName = industryToQueueMap.get(l.Industry);
                if (queueMap.containsKey(queueDevName)) {
                    l.OwnerId = queueMap.get(queueDevName);
                }
            }
        }
    }
}