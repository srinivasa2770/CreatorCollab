public with sharing class PaymentController {

    @AuraEnabled
    public static void markPaymentReceived(
        Id paymentId,
        Date receivedDate,
        String transactionReference
    ) {

        if (paymentId == null || receivedDate == null) {
            throw new AuraHandledException(
                'Payment ID and received date are required.'
            );
        }

        Payment__c payment = [
            SELECT Id,
                   Payment_Status__c,
                   Payment_Date__c,
                   Transaction_Reference__c
            FROM Payment__c
            WHERE Id = :paymentId
            LIMIT 1
        ];

        payment.Payment_Status__c = 'Received';
        payment.Payment_Date__c = receivedDate;
        payment.Transaction_Reference__c = transactionReference;

        update payment;
    }
}