public class largest {
    public static Integer Findmax(Integer a, Integer b, Integer c){
        Integer max = a;
        if(a>max){
            return a;
        }
        else if(b>max){
            return b;
        }
        else{
            return c;
        }
    }
}