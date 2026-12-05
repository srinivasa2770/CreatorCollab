public class Motorcycle {
	public string model;
    public string color;
    public Integer horsepower;
    
    /*public Motorcycle(string model, string color, Integer horsepower){
        this.model = model;
        this.color = color;
        this.horsepower = horsepower;
    }*/
    
    public void displayDetails(){
        system.debug('Model: '+model + ',Color:'+color + ',Horespower: '+horsepower );
    }
}