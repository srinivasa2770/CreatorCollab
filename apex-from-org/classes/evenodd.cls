public class evenodd {
    public static void checkNumber(){
        List<Integer> numbers = new List<Integer>{10,15,22,7,8};
            
            for(Integer num : numbers){
                if(Math.mod(num,2)==0){
                    System.debug(num+'is Even');
                }
                else{
                    System.debug(num+'is Odd');
                }
            }
            }
}