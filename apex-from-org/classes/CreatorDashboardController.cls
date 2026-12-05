public with sharing class CreatorDashboardController {
  @AuraEnabled(cacheable=true)
  public static DashboardData getDashboardData() {
    if (UserInfo.getUserType() == 'Guest') {
      throw new AuraHandledException(
        'Creator dashboard data is available to signed-in users only.'
      );
    }

    DashboardData data = new DashboardData();
    data.totalRequests = 0;
    data.newRequests = 0;
    data.activeCampaigns = 0;
    data.completedCampaigns = 0;
    data.totalCampaigns = 0;
    data.totalPaymentsReceived = 0;
    data.receivedPaymentCount = 0;
    data.pendingPayments = 0;
    data.pendingPaymentCount = 0;
    data.currencyIsoCode = UserInfo.getDefaultCurrency();
    data.recentRequests = new List<RequestSummary>();
    data.recentCampaigns = new List<CampaignSummary>();
    data.recentDeliverables = new List<DeliverableSummary>();
    data.recentPayments = new List<PaymentSummary>();

    try {
      data.totalRequests = [
        SELECT COUNT()
        FROM Collaboration_Request__c
        WITH USER_MODE
      ];
      data.newRequests = [
        SELECT COUNT()
        FROM Collaboration_Request__c
        WHERE Requested_status__c = 'New'
        WITH USER_MODE
      ];
      data.activeCampaigns = [
        SELECT COUNT()
        FROM Campaign__c
        WHERE Campaign_Status__c = 'In Progress'
        WITH USER_MODE
      ];
      data.completedCampaigns = [
        SELECT COUNT()
        FROM Campaign__c
        WHERE Campaign_Status__c = 'Completed'
        WITH USER_MODE
      ];
      data.totalCampaigns = [
        SELECT COUNT()
        FROM Campaign__c
        WITH USER_MODE
      ];
      data.totalDeliverables = [
        SELECT COUNT()
        FROM Deliverable__c
        WITH USER_MODE
      ];
      data.totalPaymentRecords = [
        SELECT COUNT()
        FROM Payment__c
        WITH USER_MODE
      ];

      AggregateResult receivedPayments = [
        SELECT COUNT(Id) paymentCount, SUM(Payment__c) paymentAmount
        FROM Payment__c
        WHERE Payment_Status__c = 'Received'
        WITH USER_MODE
      ];
      data.receivedPaymentCount = (Integer) receivedPayments.get(
        'paymentCount'
      );
      data.totalPaymentsReceived = (Decimal) receivedPayments.get(
        'paymentAmount'
      );
      if (data.totalPaymentsReceived == null) {
        data.totalPaymentsReceived = 0;
      }

      AggregateResult pendingPayments = [
        SELECT COUNT(Id) paymentCount, SUM(Payment__c) paymentAmount
        FROM Payment__c
        WHERE Payment_Status__c = 'Pending'
        WITH USER_MODE
      ];
      data.pendingPaymentCount = (Integer) pendingPayments.get('paymentCount');
      data.pendingPayments = (Decimal) pendingPayments.get('paymentAmount');
      if (data.pendingPayments == null) {
        data.pendingPayments = 0;
      }

      for (Collaboration_Request__c requestRecord : [
        SELECT
          Id,
          Name,
          Campaign_Title__c,
          Collaboration_Type__c,
          Platform__c,
          Requested_status__c,
          Request_Date__c
        FROM Collaboration_Request__c
        WITH USER_MODE
        ORDER BY Request_Date__c DESC NULLS LAST, CreatedDate DESC
        LIMIT 50
      ]) {
        RequestSummary row = new RequestSummary();
        row.id = requestRecord.Id;
        row.name = requestRecord.Name;
        row.campaignTitle = requestRecord.Campaign_Title__c;
        row.collaborationType = requestRecord.Collaboration_Type__c;
        row.platform = requestRecord.Platform__c;
        row.status = requestRecord.Requested_status__c;
        row.requestDate = requestRecord.Request_Date__c;
        data.recentRequests.add(row);
      }

      for (Campaign__c campaignRecord : [
        SELECT
          Id,
          Name,
          Campaign_Status__c,
          Start_Date__c,
          End_Date__c,
          Aggreged__c
        FROM Campaign__c
        WITH USER_MODE
        ORDER BY CreatedDate DESC
        LIMIT 50
      ]) {
        CampaignSummary row = new CampaignSummary();
        row.id = campaignRecord.Id;
        row.name = campaignRecord.Name;
        row.status = campaignRecord.Campaign_Status__c;
        row.startDate = campaignRecord.Start_Date__c;
        row.endDate = campaignRecord.End_Date__c;
        row.agreedAmount = campaignRecord.Aggreged__c;
        data.recentCampaigns.add(row);
      }

      for (Deliverable__c deliverableRecord : [
        SELECT
          Id,
          Name,
          Campaign__c,
          Campaign__r.Name,
          Platform__c,
          Content_Type__c,
          Due_Date__c,
          Status__c
        FROM Deliverable__c
        WITH USER_MODE
        ORDER BY Due_Date__c ASC NULLS LAST, CreatedDate DESC
        LIMIT 50
      ]) {
        DeliverableSummary row = new DeliverableSummary();
        row.id = deliverableRecord.Id;
        row.name = deliverableRecord.Name;
        row.campaignName = deliverableRecord.Campaign__r == null
          ? null
          : deliverableRecord.Campaign__r.Name;
        row.platform = deliverableRecord.Platform__c;
        row.contentType = deliverableRecord.Content_Type__c;
        row.dueDate = deliverableRecord.Due_Date__c;
        row.status = deliverableRecord.Status__c;
        data.recentDeliverables.add(row);
      }

      for (Payment__c paymentRecord : [
        SELECT
          Id,
          Name,
          Campaign__c,
          Campaign__r.Name,
          Payment__c,
          Payment_Date__c,
          Expected_Payment_Date__c,
          Payment_Type__c,
          Payment_Status__c
        FROM Payment__c
        WITH USER_MODE
        ORDER BY Expected_Payment_Date__c ASC NULLS LAST, CreatedDate DESC
        LIMIT 50
      ]) {
        PaymentSummary row = new PaymentSummary();
        row.id = paymentRecord.Id;
        row.name = paymentRecord.Name;
        row.campaignName = paymentRecord.Campaign__r == null
          ? null
          : paymentRecord.Campaign__r.Name;
        row.amount = paymentRecord.Payment__c;
        row.paymentDate = paymentRecord.Payment_Date__c;
        row.expectedPaymentDate = paymentRecord.Expected_Payment_Date__c;
        row.paymentType = paymentRecord.Payment_Type__c;
        row.status = paymentRecord.Payment_Status__c;
        data.recentPayments.add(row);
      }
    } catch (QueryException e) {
      throw new AuraHandledException(
        'Dashboard data could not be loaded. Confirm that you have read access to collaboration requests, campaigns, deliverables, payments, and the fields used in the dashboard.'
      );
    }

    return data;
  }

  public class DashboardData {
    @AuraEnabled
    public Integer totalRequests { get; set; }
    @AuraEnabled
    public Integer newRequests { get; set; }
    @AuraEnabled
    public Integer activeCampaigns { get; set; }
    @AuraEnabled
    public Integer completedCampaigns { get; set; }
    @AuraEnabled
    public Integer totalCampaigns { get; set; }
    @AuraEnabled
    public Integer totalDeliverables { get; set; }
    @AuraEnabled
    public Integer totalPaymentRecords { get; set; }
    @AuraEnabled
    public Decimal totalPaymentsReceived { get; set; }
    @AuraEnabled
    public Integer receivedPaymentCount { get; set; }
    @AuraEnabled
    public Decimal pendingPayments { get; set; }
    @AuraEnabled
    public Integer pendingPaymentCount { get; set; }
    @AuraEnabled
    public String currencyIsoCode { get; set; }
    @AuraEnabled
    public List<RequestSummary> recentRequests { get; set; }
    @AuraEnabled
    public List<CampaignSummary> recentCampaigns { get; set; }
    @AuraEnabled
    public List<DeliverableSummary> recentDeliverables { get; set; }
    @AuraEnabled
    public List<PaymentSummary> recentPayments { get; set; }
  }

  public class RequestSummary {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String campaignTitle { get; set; }
    @AuraEnabled
    public String collaborationType { get; set; }
    @AuraEnabled
    public String platform { get; set; }
    @AuraEnabled
    public String status { get; set; }
    @AuraEnabled
    public Date requestDate { get; set; }
  }

  public class CampaignSummary {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String status { get; set; }
    @AuraEnabled
    public Date startDate { get; set; }
    @AuraEnabled
    public Date endDate { get; set; }
    @AuraEnabled
    public Decimal agreedAmount { get; set; }
  }

  public class DeliverableSummary {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String campaignName { get; set; }
    @AuraEnabled
    public String platform { get; set; }
    @AuraEnabled
    public String contentType { get; set; }
    @AuraEnabled
    public Date dueDate { get; set; }
    @AuraEnabled
    public String status { get; set; }
  }

  public class PaymentSummary {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String campaignName { get; set; }
    @AuraEnabled
    public Decimal amount { get; set; }
    @AuraEnabled
    public Date paymentDate { get; set; }
    @AuraEnabled
    public Date expectedPaymentDate { get; set; }
    @AuraEnabled
    public String paymentType { get; set; }
    @AuraEnabled
    public String status { get; set; }
  }
}