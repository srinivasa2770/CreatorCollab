public class Employee {
    private Decimal salary;
    
    /*public void Employee(String name,Decimal salary){
        this.name = name;
        this.salary = salary;
    }
*/
    
    public void setSalary(Decimal sal){
        if(sal>0){
            salary = sal;
        }
        else{
            System.debug('salary should be greater than 0');
        }
    }
    public Decimal getSalary(){
        return salary;
    }

}