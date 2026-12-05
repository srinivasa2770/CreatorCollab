@isTest
private class BrandCollaborationControllerTest {

    // Create sample input data
    private static BrandCollaborationController.CollaborationRequestInput
        createInput() {

        BrandCollaborationController.CollaborationRequestInput inputData =
            new BrandCollaborationController.CollaborationRequestInput();

        inputData.companyName = 'Tech Brand';
        inputData.brandEmail = 'tech@example.com';
        inputData.phoneNumber = '9876543210';
        inputData.website = 'https://example.com';
        inputData.industry = 'Tech & devices';

        inputData.campaignTitle = 'Product Promotion';
        inputData.collaborationType = 'Paid Promotion';
        inputData.platform = 'YouTube';
        inputData.proposedBudget = 10000;
        inputData.proposedDeadline = Date.today().addDays(30);
        inputData.description = 'Product promotion campaign';

        return inputData;
    }

    // Test 1: Register a new Brand and submit request
    @isTest
    static void testNewBrandSubmission() {

        BrandCollaborationController.CollaborationRequestInput inputData =
            createInput();

        Test.startTest();

        BrandCollaborationController.SubmissionResult result =
            BrandCollaborationController.submitCollaborationRequest(
                inputData
            );

        Test.stopTest();

        Collaboration_Request__c req = [
            SELECT Id, Brand__c, Requested_Status__c,
                   Proposed__c, Request_Date__c
            FROM Collaboration_Request__c
            WHERE Id = :result.requestId
        ];

        System.assertNotEquals(null, result.brandId);
        System.assertNotEquals(null, result.requestId);

        System.assertEquals(result.brandId, req.Brand__c);
        System.assertEquals('New', req.Requested_Status__c);
        System.assertEquals(10000, req.Proposed__c);
        System.assertEquals(Date.today(), req.Request_Date__c);

        System.assertEquals(
            'Collaboration request submitted successfully.',
            result.message
        );

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Brand__c
             WHERE Brand_Email__c = 'tech@example.com']
        );
    }

    // Test 2: Reuse an existing Brand
    @isTest
    static void testExistingBrandSubmission() {

        Brand__c brand = new Brand__c(
            Name = 'Existing Brand',
            Brand_Email__c = 'existing@example.com',
            Industry__c = 'Tech & devices'
        );

        insert brand;

        BrandCollaborationController.CollaborationRequestInput inputData =
            createInput();

        inputData.brandEmail = 'existing@example.com';

        Test.startTest();

        BrandCollaborationController.SubmissionResult result =
            BrandCollaborationController.submitCollaborationRequest(
                inputData
            );

        Test.stopTest();

        Collaboration_Request__c req = [
            SELECT Id, Brand__c, Requested_Status__c
            FROM Collaboration_Request__c
            WHERE Id = :result.requestId
        ];

        System.assertEquals(brand.Id, result.brandId);
        System.assertEquals(brand.Id, req.Brand__c);
        System.assertEquals('New', req.Requested_Status__c);

        System.assertEquals(
            1,
            [SELECT COUNT() FROM Brand__c
             WHERE Brand_Email__c = 'existing@example.com']
        );
    }

    // Test 3: Validate missing required fields
    @isTest
    static void testInvalidSubmission() {

        BrandCollaborationController.CollaborationRequestInput inputData =
            createInput();

        inputData.companyName = null;

        Test.startTest();

        try {

            BrandCollaborationController.submitCollaborationRequest(
                inputData
            );

            System.assert(false, 'Expected validation exception.');

        } catch (AuraHandledException e) {

            System.assert(true, 'Validation exception received.');
        }

        Test.stopTest();
    }

    // Test 4: Validate negative budget
    @isTest
    static void testNegativeBudget() {

        BrandCollaborationController.CollaborationRequestInput inputData =
            createInput();

        inputData.proposedBudget = -500;

        Test.startTest();

        try {

            BrandCollaborationController.submitCollaborationRequest(
                inputData
            );

            System.assert(false, 'Expected negative budget exception.');

        } catch (AuraHandledException e) {

            System.assert(true, 'Negative budget was rejected.');
        }

        Test.stopTest();
    }

    // Test 5: Validate null input
    @isTest
    static void testNullInput() {

        Test.startTest();

        try {

            BrandCollaborationController.submitCollaborationRequest(null);

            System.assert(false, 'Expected null input exception.');

        } catch (AuraHandledException e) {

            System.assert(true, 'Null input was rejected.');
        }

        Test.stopTest();
    }
}