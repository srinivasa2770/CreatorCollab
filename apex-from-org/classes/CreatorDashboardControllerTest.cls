@IsTest
private class CreatorDashboardControllerTest {
  @IsTest
  static void returnsDashboardMetricsAndRecentRecords() {
    Brand__c brandRecord = new Brand__c(
      Name = 'Dashboard test brand',
      Brand_Email__c = 'dashboard@example.com',
      Industry__c = 'Fashion'
    );
    insert brandRecord;

    Collaboration_Request__c newRequest = new Collaboration_Request__c(
      Brand__c = brandRecord.Id,
      Request_Date__c = Date.today(),
      Campaign_Title__c = 'Spring creator launch',
      Requested_status__c = 'New'
    );
    Collaboration_Request__c acceptedRequest = new Collaboration_Request__c(
      Brand__c = brandRecord.Id,
      Request_Date__c = Date.today().addDays(-1),
      Campaign_Title__c = 'Summer creator launch',
      Requested_status__c = 'Accepted'
    );
    insert new List<Collaboration_Request__c>{ newRequest, acceptedRequest };

    Campaign__c activeCampaign = new Campaign__c(
      Name = 'Active campaign',
      Collaboration_Request__c = newRequest.Id,
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addDays(14),
      Campaign_Status__c = 'In Progress'
    );
    Campaign__c completedCampaign = new Campaign__c(
      Name = 'Completed campaign',
      Collaboration_Request__c = acceptedRequest.Id,
      Start_Date__c = Date.today().addDays(-30),
      End_Date__c = Date.today().addDays(-1),
      Campaign_Status__c = 'Completed'
    );
    insert new List<Campaign__c>{ activeCampaign, completedCampaign };

    insert new List<Payment__c>{
      new Payment__c(
        Campaign__c = activeCampaign.Id,
        Payment__c = 250,
        Payment_Date__c = Date.today(),
        Payment_Status__c = 'Received'
      ),
      new Payment__c(
        Campaign__c = activeCampaign.Id,
        Payment__c = 75,
        Expected_Payment_Date__c = Date.today().addDays(7),
        Payment_Status__c = 'Pending'
      )
    };
    insert new Deliverable__c(
      Campaign__c = activeCampaign.Id,
      Platform__c = 'Instagram',
      Content_Type__c = 'Reel',
      Due_Date__c = Date.today().addDays(3),
      Status__c = 'In Progress'
    );

    Test.startTest();
    CreatorDashboardController.DashboardData data = CreatorDashboardController.getDashboardData();
    Test.stopTest();

    System.assertEquals(2, data.totalRequests);
    System.assertEquals(1, data.newRequests);
    System.assertEquals(1, data.activeCampaigns);
    System.assertEquals(1, data.completedCampaigns);
    System.assertEquals(2, data.totalCampaigns);
    System.assertEquals(1, data.totalDeliverables);
    System.assertEquals(2, data.totalPaymentRecords);
    System.assertEquals(250, data.totalPaymentsReceived);
    System.assertEquals(1, data.receivedPaymentCount);
    System.assertEquals(75, data.pendingPayments);
    System.assertEquals(1, data.pendingPaymentCount);
    System.assertEquals(2, data.recentRequests.size());
    System.assertEquals(2, data.recentCampaigns.size());
    System.assertEquals(1, data.recentDeliverables.size());
    System.assertEquals(
      'Active campaign',
      data.recentDeliverables[0].campaignName
    );
    System.assertEquals(2, data.recentPayments.size());
  }
}