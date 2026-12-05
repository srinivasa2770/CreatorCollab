@isTest
private class PaymentTriggerHandlerTest {

    private static Campaign__c createCampaign() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Payment Trigger Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Aggreged__c = 20000
        );

        insert campaign;
        return campaign;
    }

    @isTest
    static void testPendingPayment() {

        Campaign__c campaign = createCampaign();

        Payment__c payment = new Payment__c(
            Campaign__c = campaign.Id,
            Payment__c = 5000,
            Expected_Payment_Date__c = Date.today().addDays(10)
        );

        Test.startTest();
        insert payment;
        Test.stopTest();

        Payment__c savedPayment = [
            SELECT Payment_Status__c
            FROM Payment__c
            WHERE Id = :payment.Id
        ];

        System.assertEquals('Pending', savedPayment.Payment_Status__c);
    }

    @isTest
    static void testOverduePayment() {

        Campaign__c campaign = createCampaign();

        Payment__c payment = new Payment__c(
            Campaign__c = campaign.Id,
            Payment__c = 5000,
            Expected_Payment_Date__c = Date.today().addDays(-5)
        );

        Test.startTest();
        insert payment;
        Test.stopTest();

        Payment__c savedPayment = [
            SELECT Payment_Status__c
            FROM Payment__c
            WHERE Id = :payment.Id
        ];

        System.assertEquals('Overdue', savedPayment.Payment_Status__c);
    }

    @isTest
    static void testReceivedPayment() {

        Campaign__c campaign = createCampaign();

        Payment__c payment = new Payment__c(
            Campaign__c = campaign.Id,
            Payment__c = 5000,
            Expected_Payment_Date__c = Date.today().addDays(10),
            Payment_Date__c = Date.today()
        );

        Test.startTest();
        insert payment;
        Test.stopTest();

        Payment__c savedPayment = [
            SELECT Payment_Status__c
            FROM Payment__c
            WHERE Id = :payment.Id
        ];

        System.assertEquals('Received', savedPayment.Payment_Status__c);
    }

    @isTest
    static void testInvalidPaymentAmount() {

        Campaign__c campaign = createCampaign();

        Payment__c payment = new Payment__c(
            Campaign__c = campaign.Id,
            Payment__c = -100,
            Expected_Payment_Date__c = Date.today().addDays(10)
        );

        Test.startTest();

        try {
            insert payment;
            System.assert(false, 'Negative payment should be rejected.');
        } catch (DmlException e) {
            System.assert(
                e.getMessage().contains(
                    'Payment amount must be greater than zero.'
                )
            );
        }

        Test.stopTest();
    }
}