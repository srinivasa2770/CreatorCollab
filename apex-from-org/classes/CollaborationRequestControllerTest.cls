@isTest
private class CollaborationRequestControllerTest {

    private static Collaboration_Request__c createRequest(
        String statusValue
    ) {
        Brand__c brand = new Brand__c(
            Name = 'Test Brand',
            Brand_Email__c = 'brand@test.com'
        );
        insert brand;

        Collaboration_Request__c req =
            new Collaboration_Request__c(
                Brand__c = brand.Id,
                Request_Date__c = Date.today(),
                Campaign_Title__c = 'Test Campaign',
                Collaboration_Type__c = 'Paid Promotion',
                Platform__c = 'YouTube',
                Proposed__c = 15000,
                Proposed_Deadline__c = Date.today().addDays(30),
                Description__c = 'Test collaboration',
                Requested_status__c = statusValue
            );

        insert req;
        return req;
    }

    @isTest
    static void testAcceptRequest() {

        Collaboration_Request__c req = createRequest('New');

        Test.startTest();
        CollaborationRequestController.acceptRequest(req.Id);
        Test.stopTest();

        Collaboration_Request__c updatedReq = [
            SELECT Requested_status__c
            FROM Collaboration_Request__c
            WHERE Id = :req.Id
        ];

        System.assertEquals('Accepted', updatedReq.Requested_status__c);

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Campaign__c
             WHERE Collaboration_Request__c = :req.Id]
        );
    }

    @isTest
    static void testRejectRequest() {

        Collaboration_Request__c req = createRequest('New');

        Test.startTest();
        CollaborationRequestController.rejectRequest(req.Id);
        Test.stopTest();

        Collaboration_Request__c updatedReq = [
            SELECT Requested_status__c
            FROM Collaboration_Request__c
            WHERE Id = :req.Id
        ];

        System.assertEquals('Rejected', updatedReq.Requested_status__c);
    }

    @isTest
    static void testCannotAcceptRejectedRequest() {

        Collaboration_Request__c req = createRequest('Rejected');

        Test.startTest();

        try {
            CollaborationRequestController.acceptRequest(req.Id);
            System.assert(false, 'Expected exception.');
        } catch (AuraHandledException e) {
            System.assert(true);
        }

        Test.stopTest();
    }

    @isTest
    static void testGetRequests() {

        createRequest('New');

        Test.startTest();
        List<Collaboration_Request__c> requests =
            CollaborationRequestController.getRequests();
        Test.stopTest();

        System.assertEquals(1, requests.size());
    }
}