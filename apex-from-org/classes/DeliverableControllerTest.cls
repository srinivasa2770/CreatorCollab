@isTest
private class DeliverableControllerTest {

    // Helper method to create a Campaign
    private static Campaign__c createCampaign() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Creator Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Aggreged__c = 10000
        );

        insert campaign;
        return campaign;
    }

    // Helper method to create a Deliverable
    private static Deliverable__c createDeliverable(Id campaignId) {

        Deliverable__c deliverable = new Deliverable__c(
            Campaign__c = campaignId,
            Platform__c = 'YouTube',
            Content_Type__c = 'Video',
            Due_Date__c = Date.today().addDays(10),
            Status__c = 'Pending',
            Description__c = 'Create a product promotion video'
        );

        insert deliverable;
        return deliverable;
    }

    // Test 1: Create Deliverable
    @isTest
    static void testCreateDeliverable() {

        Campaign__c campaign = createCampaign();

        Test.startTest();

        Id deliverableId = DeliverableController.createDeliverable(
            campaign.Id,
            'YouTube',
            'Video',
            Date.today().addDays(10),
            'Create a product promotion video'
        );

        Test.stopTest();

        Deliverable__c result = [
            SELECT Id, Campaign__c, Platform__c,
                   Content_Type__c, Status__c
            FROM Deliverable__c
            WHERE Id = :deliverableId
        ];

        System.assertEquals(campaign.Id, result.Campaign__c);
        System.assertEquals('YouTube', result.Platform__c);
        System.assertEquals('Video', result.Content_Type__c);
        System.assertEquals('Pending', result.Status__c);
    }

    // Test 2: Get Deliverables
    @isTest
    static void testGetDeliverables() {

        Campaign__c campaign = createCampaign();

        createDeliverable(campaign.Id);

        Test.startTest();

        List<Deliverable__c> results =
            DeliverableController.getDeliverables(campaign.Id);

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(
            campaign.Id,
            results[0].Campaign__c
        );
    }

    // Test 3: Update Deliverable Status
    @isTest
    static void testUpdateDeliverableStatus() {

        Campaign__c campaign = createCampaign();

        Deliverable__c deliverable =
            createDeliverable(campaign.Id);

        Test.startTest();

        DeliverableController.updateDeliverableStatus(
            deliverable.Id,
            'Completed'
        );

        Test.stopTest();

        Deliverable__c updatedRecord = [
            SELECT Id, Status__c
            FROM Deliverable__c
            WHERE Id = :deliverable.Id
        ];

        System.assertEquals(
            'Completed',
            updatedRecord.Status__c
        );
    }

    // Test 4: Update Content URL
    @isTest
    static void testUpdateContentUrl() {

        Campaign__c campaign = createCampaign();

        Deliverable__c deliverable =
            createDeliverable(campaign.Id);

        String expectedUrl =
            'https://youtube.com/watch?v=12345';

        Test.startTest();

        DeliverableController.updateContentUrl(
            deliverable.Id,
            expectedUrl
        );

        Test.stopTest();

        Deliverable__c updatedRecord = [
            SELECT Id, Content_URL__c
            FROM Deliverable__c
            WHERE Id = :deliverable.Id
        ];

        System.assertEquals(
            expectedUrl,
            updatedRecord.Content_URL__c
        );
    }
}