@isTest
private class PaymentControllerTest {

    private static Campaign__c createCampaign() {

        Campaign__c campaign = new Campaign__c(
            Name = 'Payment Test Campaign',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Aggreged__c = 20000
        );

        insert campaign;
        return campaign;
    }

    @isTest
    static void testRecordPendingPayment() {

        Campaign__c campaign = createCampaign();

        Test.startTest();

        Id paymentId = PaymentController.recordPayment(
            campaign.Id,
            5000,
            Date.today().addDays(10),
            null,
            'Advance',
            'Bank Transfer',
            'TXN001'
        );

        Test.stopTest();

        Payment__c payment = [
            SELECT Id, Payment__c, Payment_Status__c
            FROM Payment__c
            WHERE Id = :paymentId
        ];

        System.assertEquals(5000, payment.Payment__c);
        System.assertEquals('Pending', payment.Payment_Status__c);
    }

    @isTest
    static void testRecordReceivedPayment() {

        Campaign__c campaign = createCampaign();

        Test.startTest();

        Id paymentId = PaymentController.recordPayment(
            campaign.Id,
            5000,
            Date.today(),
            Date.today(),
            'Advance',
            'Bank Transfer',
            'TXN002'
        );

        Test.stopTest();

        Payment__c payment = [
            SELECT Payment_Status__c
            FROM Payment__c
            WHERE Id = :paymentId
        ];

        System.assertEquals('Received', payment.Payment_Status__c);
    }

    @isTest
    static void testGetPayments() {

        Campaign__c campaign = createCampaign();

        PaymentController.recordPayment(
            campaign.Id,
            5000,
            Date.today().addDays(10),
            null,
            'Advance',
            'Bank Transfer',
            'TXN003'
        );

        Test.startTest();

        List<Payment__c> payments =
            PaymentController.getPayments(campaign.Id);

        Test.stopTest();

        System.assertEquals(1, payments.size());
    }

    @isTest
    static void testMarkPaymentReceived() {

        Campaign__c campaign = createCampaign();

        Id paymentId = PaymentController.recordPayment(
            campaign.Id,
            5000,
            Date.today().addDays(10),
            null,
            'Advance',
            'Bank Transfer',
            'TXN004'
        );

        Test.startTest();

        PaymentController.markPaymentReceived(
            paymentId,
            Date.today(),
            'TXN004-RECEIVED'
        );

        Test.stopTest();

        Payment__c payment = [
            SELECT Payment_Status__c, Payment_Date__c,
                   Transaction_Reference__c
            FROM Payment__c
            WHERE Id = :paymentId
        ];

        System.assertEquals('Received', payment.Payment_Status__c);
        System.assertEquals(Date.today(), payment.Payment_Date__c);
        System.assertEquals(
            'TXN004-RECEIVED',
            payment.Transaction_Reference__c
        );
    }

    @isTest
    static void testNegativePayment() {

        Campaign__c campaign = createCampaign();

        Test.startTest();

        try {
            PaymentController.recordPayment(
                campaign.Id,
                -100,
                Date.today().addDays(10),
                null,
                'Advance',
                'Bank Transfer',
                'TXN005'
            );

            System.assert(false, 'Expected payment validation exception.');

        } catch (AuraHandledException e) {
            System.assert(true);
        }

        Test.stopTest();
    }
}