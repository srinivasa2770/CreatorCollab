@RestResource(urlmapping='/Contactcreate/*')
global class ContactWebService {
    @HttpPost
  global static string Contactcreation(){
        Restrequest req = restContext.request;
        String body = req.requestBody.tostring();
        
        
        map<string,object> data = (map<string,object>)JSON.DeserializeUntyped(body);
        Contact con = new Contact();
        con.FirstName=(string)data.get('fname');
        con.LastName=(string)data.get('lname');
        con.MobilePhone=(string)data.get('MobilePhone');
        
        insert con;
        return 'con was created succefully with contactId'+con.Id;
    }
}