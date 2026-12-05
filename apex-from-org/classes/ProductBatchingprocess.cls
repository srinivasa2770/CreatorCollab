public class ProductBatchingprocess implements database.batchable<sobject>{
    
    public database.queryLocator start(database.batchableContext bc){
        return database.getquerylocator('Select id, Product_Price__c, product_name__c,	Discounted_festival_price__c from Bajaj_product__c');
        
    }
    
    public void execute(database.batchablecontext bc, list<Bajaj_product__c> prodlist){
        for(Bajaj_product__c bp : prodlist){
            bp.Discounted_festival_price__c = bp.Product_Price__c*0.9;
        }
        update prodlist;
    }
    public void finish(database.batchableContext bc){
        System.debug('Discount was add successfully');
    }
    

}