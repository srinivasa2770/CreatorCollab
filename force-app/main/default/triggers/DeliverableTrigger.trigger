trigger DeliverableTrigger on Deliverable__c (
    after insert,
    after update
) {
    DeliverableTriggerHandlerr.updateCampaignStatus(
        Trigger.new,
        Trigger.isUpdate ? Trigger.oldMap : null
    );
}