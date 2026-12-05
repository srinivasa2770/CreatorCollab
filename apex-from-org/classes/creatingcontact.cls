public class creatingcontact{

	@AuraEnabled(cacheable=true)
	public static void contactcreation(String fname, String lname, String phone ) {
		// Your logic here
		 try {
            Contact bc = new Contact();
            bc.FirstName = fname;
            bc.LastName = lname;
            bc.Phone = phone;
            insert bc;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());

	}

}
}