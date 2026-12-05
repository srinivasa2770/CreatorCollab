public class AccountClass {
    Public static  void createAccRecord(){
        List<Account> accList = [SELECT  Name, Industry FROM Account LIMIT 5];
        
        for(Account acc : accList){
            System.debug('Name: '+ acc.Name +'Industry: ' + acc.Industry );
        }
    }
}