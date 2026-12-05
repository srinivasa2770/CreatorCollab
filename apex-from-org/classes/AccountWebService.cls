@RestResource(urlmapping='/Accountcreate/*')
global class AccountWebService {
 	@HttpPost
    global static string Accountcreation(){
        Restrequest req = restContext.request;
        String body = req.requestBody.tostring();
        
        
        map<string,object> data = (map<string,object>)JSON.DeserializeUntyped(body);
        account acc = new account();
        acc.Name=(string)data.get('name');
        acc.Phone=(string)data.get('Phone');
        acc.Industry=(string)data.get('Industry');
        
        insert acc;
        return 'Account was created succefully with accountId'+acc.Id;
    }
}