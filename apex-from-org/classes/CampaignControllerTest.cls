@isTest
private class CampaignControllerTest {

    @isTest
    static void testCreateCampaign() {

        Test.startTest();

        Id campaignId = CampaignController.createCampaign(
            'Summer Promotion',
            Date.today(),
            Date.today().addDays(30),
            20000,
            'Summer promotional campaign'
        );

        Test.stopTest();

        Campaign__c campaign = [
            SELECT Id, Name, Aggreged__c
            FROM Campaign__c
            WHERE Id = :campaignId
        ];

        System.assertEquals('Summer Promotion', campaign.Name);
        System.assertEquals(20000, campaign.Aggreged__c);
    }

    @isTest
    static void testGetCampaigns() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Test Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(20),
            Aggreged__c = 10000
        );
        insert campaign;

        Test.startTest();
        List<Campaign__c> campaigns =
            CampaignController.getCampaigns();
        Test.stopTest();

        System.assertEquals(1, campaigns.size());
    }

    @isTest
    static void testUpdateCampaignStatus() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Test Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(20),
            Aggreged__c = 10000
        );
        insert campaign;

        Test.startTest();
        CampaignController.updateCampaignStatus(
            campaign.Id,
            'Completed'
        );
        Test.stopTest();

        Campaign__c updatedCampaign = [
            SELECT Campaign_Status__c
            FROM Campaign__c
            WHERE Id = :campaign.Id
        ];

        System.assertEquals(
            'Completed',
            updatedCampaign.Campaign_Status__c
        );
    }

    @isTest
    static void testInvalidCampaignDates() {

        Test.startTest();

        try {
            CampaignController.createCampaign(
                'Invalid Campaign',
                Date.today(),
                Date.today().addDays(-5),
                10000,
                'Invalid dates'
            );

            System.assert(false, 'Expected date validation exception.');

        } catch (AuraHandledException e) {
            System.assert(true);
        }

        Test.stopTest();
    }
}