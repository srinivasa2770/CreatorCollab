public class Future_method {
    @future
    public static void updateContacts(Set<Id> accountIds){
        
        List<Contact> conlist = [
            SELECT Id, Description, AccountId FROM Contact 
            WHERE AccountId IN :accountIds
        ];
        
        for(Contact con : conlist){
            con.Description = 'update the description';
        }
        
        update conlist;
    }
}