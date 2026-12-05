public class Createcustomer {

    @AuraEnabled
    public static void insertcustomer(String name, String email, String address, String phone) {

        try {
            Bajaj_Customer__c bc = new Bajaj_Customer__c();
            bc.Customer_Name__c = name;
            bc.Customer_Phone__c = phone;
            bc.Customer_Email__c = email;
            bc.Customer_Address__c = address;

            insert bc;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}