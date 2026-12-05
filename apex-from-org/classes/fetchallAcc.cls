public class fetchallAcc {
    Public static void complet(){
        List<Account> accList =[SELECT Id, Industry FROM Account LIMIT 1];
        if(!accList.isEmpty()){
            accList[0].Industry ='Electronics';
            update accList;
            
        }
        System.debug(accList);
       
    }
}