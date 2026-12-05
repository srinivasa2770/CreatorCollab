public class AccountQueueable {
	Map<String,String> carmodels = new Map<String,String>();
    public AccountQueueable(){
    carmodels.put('BMW M5', '3C');
    carmodels.put('BMW M3', '1C');
    }
    public void display(){
    String cost = carmodels.get('BMW M5');
        System.debug(cost);
    }
}