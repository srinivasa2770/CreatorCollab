public class stuExample {
    public static Integer greatestnumber(Integer a,Integer b, Integer c){
        if(a>b && a>c){
            return a;
        }
        else if(b>c){
            return b;
        }
        else{
            return c;
        }
    }

}