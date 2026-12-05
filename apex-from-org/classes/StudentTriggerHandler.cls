public class StudentTriggerHandler {
    
    public static void autoPhoneFormating(List<student__c> stuList){
        for(student__c stu : stuList){
           if(stu.phone_number__c != null && stu.phone_number__c.length() == 10 && !stu.phone_number__c.startsWith('+91')){
                stu.phone_number__c = '+91'+stu.phone_number__c;
              
            }

        }
        }

}