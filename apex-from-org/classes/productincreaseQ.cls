public class productincreaseQ implements queueable{
    public void execute(queueableContext qc){
        list<Bajaj_Product__c> updatedprolist = new list<Bajaj_Product__c>();
        list<Bajaj_Product__c> prodlist = [select id, Product_Name__c, Product_Price__c, updated_price__c from Bajaj_Product__c];
        for(Bajaj_Product__c pro : prodlist ){
            pro.updated_price__c = pro.Product_Price__c*1.15;
            updatedprolist.add(pro);
        }
        update updatedprolist;
    }

}