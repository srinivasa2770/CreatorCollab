public class ScheduleFestival implements schedulable {
    public void execute(schedulableContext sc){
        ProductBatchingprocess prd = new ProductBatchingprocess();
        database.executebatch(prd,50);
    }

}