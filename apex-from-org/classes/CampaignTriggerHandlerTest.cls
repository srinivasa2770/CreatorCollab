@isTest
private class CampaignTriggerHandlerTest {

    @isTest
    static void testValidCampaign() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Valid Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(20),
            Aggreged__c = 10000
        );

        Test.startTest();
        insert campaign;
        Test.stopTest();

        System.assertNotEquals(null, campaign.Id);
    }

    @isTest
    static void testInvalidCampaignDates() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Invalid Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(-5),
            Aggreged__c = 10000
        );

        Test.startTest();

        try {
            insert campaign;
            System.assert(false, 'Campaign should not be inserted.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(
                    'Campaign end date cannot be before start date.'
                )
            );
        }

        Test.stopTest();
    }

    @isTest
    static void testNegativeCampaignAmount() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Negative Amount Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(20),
            Aggreged__c = -500
        );

        Test.startTest();

        try {
            insert campaign;
            System.assert(false, 'Negative amount should be rejected.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(
                    'Agreed amount cannot be negative.'
                )
            );
        }

        Test.stopTest();
    }
}