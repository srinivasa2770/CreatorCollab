public class FutureExample {
    @future
    public static void updateaccount(Id accId){
        Account acc = [SELECT id, Description FROM Account WHERE id =:accId];
          
        acc.Description ='updated Asynchronously';
        update acc;
        
    }
}