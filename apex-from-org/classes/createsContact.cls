public class createsContact {
    Public static void accountContact(){
        Contact con =[SELECT Id FROM Contact WHERE Name ='rajashaker' LIMIt 1];
        
        delete con;
    }
}