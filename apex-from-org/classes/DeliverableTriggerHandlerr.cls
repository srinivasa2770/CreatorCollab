public class DeliverableTriggerHandlerr {

    public static void updateCampaignStatus(
        List<Deliverable__c> deliverables,
        Map<Id, SObject> oldMap
    ) {
        Set<Id> campaignIds = new Set<Id>();

        // Collect affected Campaigns
        for (Deliverable__c item : deliverables) {

            if (item.Campaign__c != null) {
                campaignIds.add(item.Campaign__c);
            }

            // Also check the old Campaign if reassigned
            if (oldMap != null && oldMap.containsKey(item.Id)) {
                Deliverable__c oldItem =
                    (Deliverable__c) oldMap.get(item.Id);

                if (oldItem.Campaign__c != null) {
                    campaignIds.add(oldItem.Campaign__c);
                }
            }
        }

        if (campaignIds.isEmpty()) {
            return;
        }

        // Initially assume all Deliverables are Submitted
        Map<Id, Boolean> allSubmitted = new Map<Id, Boolean>();

        for (Id campaignId : campaignIds) {
            allSubmitted.put(campaignId, true);
        }

        // Check every related Deliverable
        for (Deliverable__c item : [
            SELECT Id, Campaign__c, Status__c
            FROM Deliverable__c
            WHERE Campaign__c IN :campaignIds
        ]) {
            if (item.Status__c != 'Submitted') {
                allSubmitted.put(item.Campaign__c, false);
            }
        }

        List<Campaign__c> campaignsToUpdate =
            new List<Campaign__c>();

        for (Campaign__c campaign : [
            SELECT Id, Campaign_Status__c
            FROM Campaign__c
            WHERE Id IN :campaignIds
        ]) {

            String newStatus = allSubmitted.get(campaign.Id)
                ? 'Completed'
                : 'In Progress';

            if (campaign.Campaign_Status__c != newStatus) {
                campaign.Campaign_Status__c = newStatus;
                campaignsToUpdate.add(campaign);
            }
        }

        if (!campaignsToUpdate.isEmpty()) {
            update campaignsToUpdate;
        }
    }
}