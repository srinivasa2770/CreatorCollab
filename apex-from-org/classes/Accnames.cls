public class Accnames {
    public static void createAccounts(){
    List<String> Strnames = new List<String>();
        Strnames.add('hyd');
        Strnames.add('guj');
        Strnames.add('hyd');
     
    List<String> clonedlist = Strnames.clone();
        clonedlist.add('ahm');
        System.debug(clonedlist);
        System.debug(Strnames);
    /*List<String> Strname1 = new List<String>();
        Strname1.add('hyd');
        Strname1.add('guj');
        Strname1.add('hyd');
        
    Boolean areEquals = Strnames.equals(Strname1);
        System.debug(areEquals);*/
    }
}