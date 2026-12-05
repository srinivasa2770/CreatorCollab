trigger CampaignTrigger on Campaign__c (
    before insert,
    before update
) {

    CampaignTriggerHandler.validateCampaigns(Trigger.new);
}