public class AccountTriggerHandler {
    public static void beforeinsert(List<Account> accList){
        for(Account acc : accList){
            acc.Description = 'Acoount was created';
        }
    }
    
    public static void populateRating(List<Account> accList){
        for(Account acc : accList){
            if(acc.Industry != null && acc.Industry =='Media'){
                acc.Rating ='Hot';
            }
        }
    }
    
    public static void creatingOpportunity(List<Account> accList){
        List<Opportunity> oppList = new List<Opportunity>();
        for(Account acc : accList){
            Opportunity opp = new Opportunity();
            opp.Name = acc.Name;
            opp.CloseDate = System.today();
            opp.StageName ='Qualification';
            opp.AccountId = acc.Id;
            oppList.add(opp);
            
        }
        if(!oppList.isEmpty()){
            insert oppList;
        }
    }
      public static void createMessage(List<Account> accList){
        List<Notification__c> notiList = new List<Notification__c>();
        for(Account acc : accList){
            Notification__c notif = new Notification__c();
            notif.Message__c ='New Account created'+acc.Name;
            notif.Related_Record_Id__c =acc.Id;
            notiList.add(notif);
        }
        if(!notiList.isEmpty()){
            insert notiList;
        }
    }

}