public class Payment {

    public static void updatePaymentStatus(
        List<Payment__c> payments
    ) {

        for (Payment__c payment : payments) {

            if (payment.Payment__c != null &&
                payment.Payment__c <= 0) {

                payment.addError(
                    'Payment amount must be greater than zero.'
                );

                continue;
            }

            if (payment.Payment_Date__c != null) {

                payment.Payment_Status__c = 'Received';

            } else if (
                payment.Expected_Payment_Date__c != null &&
                payment.Expected_Payment_Date__c < Date.today()
            ) {

                payment.Payment_Status__c = 'Overdue';

            } else {

                payment.Payment_Status__c = 'Pending';
            }
        }
    }
}