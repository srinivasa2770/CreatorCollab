public class MyAccountController {
    public list<Account> accountList{get;set;}
    
    public 	MyAccountController(){
        accountList=[Select Id, Name From Account limit 50];
    }
}