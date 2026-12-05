public with sharing class CollaborationRequestController {

    // Accept Request and Create Campaign
    @AuraEnabled
    public static void acceptRequest(Id requestId) {

        if (requestId == null) {
            throw new AuraHandledException(
                'Request ID is required.'
            );
        }

        Savepoint sp = Database.setSavepoint();

        try {
            Collaboration_Request__c req = [
                SELECT Id, Campaign_Title__c, Proposed__c,
                       Proposed_Deadline__c, Description__c,
                       Requested_status__c
                FROM Collaboration_Request__c
                WHERE Id = :requestId
                LIMIT 1
                FOR UPDATE
            ];

            if (req.Requested_status__c == 'Rejected') {
                throw new AuraHandledException(
                    'A rejected request cannot be accepted.'
                );
            }

            List<Campaign__c> existingCampaigns = [
                SELECT Id
                FROM Campaign__c
                WHERE Collaboration_Request__c = :requestId
                LIMIT 1
            ];

            if (!existingCampaigns.isEmpty()) {
                throw new AuraHandledException(
                    'A campaign already exists for this request.'
                );
            }

            req.Requested_status__c = 'Accepted';
            update req;

            Campaign__c campaign = new Campaign__c(
                Name = req.Campaign_Title__c,
                Collaboration_Request__c = req.Id,
                Start_Date__c = Date.today(),
                End_Date__c = req.Proposed_Deadline__c,
                Aggreged__c = req.Proposed__c,
                Campaign_Description__c = req.Description__c
            );

            insert campaign;

        } catch (Exception e) {
            Database.rollback(sp);

            throw new AuraHandledException(
                'Unable to accept request: ' + e.getMessage()
            );
        }
    }

    // Reject Request
    @AuraEnabled
    public static void rejectRequest(Id requestId) {

        if (requestId == null) {
            throw new AuraHandledException(
                'Request ID is required.'
            );
        }

        Collaboration_Request__c req = [
            SELECT Id, Requested_status__c
            FROM Collaboration_Request__c
            WHERE Id = :requestId
            LIMIT 1
        ];

        if (req.Requested_status__c == 'Accepted') {
            throw new AuraHandledException(
                'An accepted request cannot be rejected.'
            );
        }

        req.Requested_status__c = 'Rejected';
        update req;
    }
}