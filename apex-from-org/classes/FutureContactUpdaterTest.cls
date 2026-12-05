@isTest
public class FutureContactUpdaterTest {
    @isTest
    static void testFutureMethode(){
        Account acc = new Account(Name ='Test');
        insert acc;
        
        Contact con = new Contact(LastName ='Test', AccountId =acc.Id);
        insert con;
        
        Test.startTest();
        Future_method.updateContacts(new Set<Id> {acc.Id});
        Test.stopTest();

        Contact result =[SELECT Description FROM Contact WHERE Id= :con.Id];
        
        System.assertEquals('update via future', result.Description);
       }
}