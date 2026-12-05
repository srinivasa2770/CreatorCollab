public with sharing class CampaignController {

    @AuraEnabled(cacheable=true)
    public static List<Campaign__c> getCampaigns() {

        return [
            SELECT Id, Name, Collaboration_Request__c,
                   Start_Date__c, End_Date__c,
                   Aggreged__c, Campaign_Status__c,
                   Total_Received__c, Remaining_Amount__c,
                   Campaign_Description__c
            FROM Campaign__c
            ORDER BY CreatedDate DESC
        ];
    }

    @AuraEnabled
    public static Id createCampaign(
        String campaignName,
        Date startDate,
        Date endDate,
        Decimal agreedAmount,
        String description
    ) {

        if (String.isBlank(campaignName) ||
            startDate == null || endDate == null) {
            throw new AuraHandledException(
                'Campaign name and dates are required.'
            );
        }

        if (endDate < startDate) {
            throw new AuraHandledException(
                'End date cannot be before start date.'
            );
        }

        if (agreedAmount != null && agreedAmount < 0) {
            throw new AuraHandledException(
                'Agreed amount cannot be negative.'
            );
        }

        Campaign__c campaign = new Campaign__c(
            Name = campaignName,
            Start_Date__c = startDate,
            End_Date__c = endDate,
            Aggreged__c = agreedAmount,
            Campaign_Description__c = description
        );

        insert campaign;

        return campaign.Id;
    }

    @AuraEnabled
    public static void updateCampaignStatus(
        Id campaignId,
        String newStatus
    ) {

        if (campaignId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException(
                'Campaign ID and status are required.'
            );
        }

        Campaign__c campaign = [
            SELECT Id, Campaign_Status__c
            FROM Campaign__c
            WHERE Id = :campaignId
            LIMIT 1
        ];

        campaign.Campaign_Status__c = newStatus;
        update campaign;
    }
}