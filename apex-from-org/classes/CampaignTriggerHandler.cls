public class CampaignTriggerHandler {

    public static void validateCampaigns(List<Campaign__c> campaigns) {

        Set<Id> campaignIds = new Set<Id>();

        // Check only Campaigns being marked as Completed
        for (Campaign__c campaign : campaigns) {

            if (campaign.Campaign_Status__c == 'Completed'
                && campaign.Id != null) {

                campaignIds.add(campaign.Id);
            }
        }

        if (campaignIds.isEmpty()) {
            return;
        }

        // Find Deliverables that are not Submitted
        Map<Id, Boolean> allSubmitted = new Map<Id, Boolean>();

        for (Id campaignId : campaignIds) {
            allSubmitted.put(campaignId, true);
        }

        for (Deliverable__c item : [
            SELECT Id, Campaign__c, Status__c
            FROM Deliverable__c
            WHERE Campaign__c IN :campaignIds
        ]) {

            if (item.Status__c != 'Submitted') {
                allSubmitted.put(item.Campaign__c, false);
            }
        }

        // Prevent Campaign completion if any Deliverable is pending
        for (Campaign__c campaign : campaigns) {

            if (campaignIds.contains(campaign.Id)
                && allSubmitted.get(campaign.Id) == false) {

                campaign.addError(
                    'Campaign cannot be Completed until all Deliverables are Submitted.'
                );
            }
        }
    }
}