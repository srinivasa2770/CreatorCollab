/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : productdetails
 * Author          : <YourName>
 * Created Date    : Jul 3, 2026
 * Last Modified By: <YourName>
 * Last Modified On: Jul 3, 2026
 * Description     : This class implements for......
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jul 3, 2026  │ <YourName>   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public class productdetails {

	@AuraEnabled(cacheable=true)
	public static list<Bajaj_Product__c> getproducts() {
		list<Bajaj_Product__c>prodlist=[SELECT Id, name, Product_Price__c,Stock_Quantity__c,Product_Name__c FROM Bajaj_Product__c];
		return prodlist;
	}

}