public with sharing class DeliverableController {

    @AuraEnabled
    public static Id createDeliverable(
        Id campaignId,
        String platform,
        String contentType,
        Date dueDate,
        String description
    ) {

        if (campaignId == null ||
            String.isBlank(contentType) ||
            dueDate == null) {
            throw new AuraHandledException(
                'Campaign, content type and due date are required.'
            );
        }

        Deliverable__c deliverable = new Deliverable__c(
            Campaign__c = campaignId,
            Platform__c = platform,
            Content_Type__c = contentType,
            Due_Date__c = dueDate,
            Description__c = description,
            Status__c = 'Pending'
        );

        insert deliverable;

        return deliverable.Id;
    }

    @AuraEnabled(cacheable=true)
    public static List<Deliverable__c> getDeliverables(
        Id campaignId
    ) {

        if (campaignId == null) {
            throw new AuraHandledException('Campaign ID is required.');
        }

        return [
            SELECT Id, Name, Campaign__c, Platform__c,
                   Content_Type__c, Due_Date__c, Status__c,
                   Content_URL__c, Description__c
            FROM Deliverable__c
            WHERE Campaign__c = :campaignId
            ORDER BY Due_Date__c ASC
        ];
    }

    @AuraEnabled
    public static void updateDeliverableStatus(
        Id deliverableId,
        String newStatus
    ) {

        if (deliverableId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException(
                'Deliverable ID and status are required.'
            );
        }

        Deliverable__c deliverable = [
            SELECT Id, Status__c
            FROM Deliverable__c
            WHERE Id = :deliverableId
            LIMIT 1
        ];

        deliverable.Status__c = newStatus;
        update deliverable;
    }

    @AuraEnabled
    public static void updateContentUrl(
        Id deliverableId,
        String contentUrl
    ) {

        if (deliverableId == null) {
            throw new AuraHandledException(
                'Deliverable ID is required.'
            );
        }

        Deliverable__c deliverable = [
            SELECT Id, Content_URL__c
            FROM Deliverable__c
            WHERE Id = :deliverableId
            LIMIT 1
        ];

        deliverable.Content_URL__c = contentUrl;
        update deliverable;
    }
}