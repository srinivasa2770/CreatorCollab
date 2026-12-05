import { LightningElement } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getDashboardData from "@salesforce/apex/CreatorDashboardController.getDashboardData";

const EMPTY_DASHBOARD = {
  totalRequests: 0,
  newRequests: 0,
  activeCampaigns: 0,
  completedCampaigns: 0,
  totalPaymentsReceived: 0,
  receivedPaymentCount: 0,
  pendingPayments: 0,
  pendingPaymentCount: 0,
  currencyIsoCode: undefined
};

const WORKSPACE_ITEMS = [
  { section: "overview", label: "Overview", icon: "utility:home" },
  {
    section: "requests",
    label: "Collaboration requests",
    icon: "standard:service_request"
  },
  { section: "campaigns", label: "Campaigns", icon: "standard:campaign" },
  {
    section: "deliverables",
    label: "Deliverables",
    icon: "standard:document"
  },
  { section: "payments", label: "Payments", icon: "standard:currency" }
];

export default class CreatorDashboard extends NavigationMixin(
  LightningElement
) {
  totalRequests = EMPTY_DASHBOARD.totalRequests;
  newRequests = EMPTY_DASHBOARD.newRequests;
  activeCampaigns = EMPTY_DASHBOARD.activeCampaigns;
  completedCampaigns = EMPTY_DASHBOARD.completedCampaigns;
  totalPaymentsReceived = EMPTY_DASHBOARD.totalPaymentsReceived;
  receivedPaymentCount = EMPTY_DASHBOARD.receivedPaymentCount;
  pendingPayments = EMPTY_DASHBOARD.pendingPayments;
  pendingPaymentCount = EMPTY_DASHBOARD.pendingPaymentCount;
  currencyIsoCode = EMPTY_DASHBOARD.currencyIsoCode;
  recentRequests = [];
  recentCampaigns = [];
  recentDeliverables = [];
  recentPayments = [];
  totalCampaigns = 0;
  totalDeliverables = 0;
  totalPaymentRecords = 0;
  activeSection = "overview";
  isLoading = true;
  hasLoaded = false;
  errorMessage = "";

  connectedCallback() {
    this.loadDashboard();
  }

  get hasRecentRequests() {
    return this.overviewRequests.length > 0;
  }

  get hasRecentCampaigns() {
    return this.overviewCampaigns.length > 0;
  }

  get overviewRequests() {
    return this.recentRequests.slice(0, 5);
  }

  get overviewCampaigns() {
    return this.recentCampaigns.slice(0, 5);
  }

  get hasWorkspaceRecords() {
    return this.workspaceRecords.length > 0;
  }

  get isOverview() {
    return this.activeSection === "overview";
  }

  get workspaceItems() {
    return WORKSPACE_ITEMS.map((item) => ({
      ...item,
      className:
        item.section === this.activeSection
          ? "nav-link nav-link_active"
          : "nav-link",
      ariaCurrent: item.section === this.activeSection ? "page" : null
    }));
  }

  get viewHeading() {
    const activeItem = WORKSPACE_ITEMS.find(
      (item) => item.section === this.activeSection
    );
    return activeItem ? activeItem.label : "Creator overview";
  }

  get viewDescription() {
    const descriptions = {
      overview:
        "Track collaboration requests, campaign deliverables, and payments in one place.",
      requests: "Review your latest creator collaboration requests.",
      campaigns: "Track campaign progress, schedules, and agreed budgets.",
      deliverables:
        "Keep upcoming content deliverables and their status in view.",
      payments: "Review received and upcoming payments for your campaigns."
    };
    return descriptions[this.activeSection];
  }

  get workspaceRecords() {
    switch (this.activeSection) {
      case "requests":
        return this.recentRequests;
      case "campaigns":
        return this.recentCampaigns;
      case "deliverables":
        return this.recentDeliverables;
      case "payments":
        return this.recentPayments;
      default:
        return [];
    }
  }

  get workspaceRecordCount() {
    const counts = {
      requests: this.totalRequests,
      campaigns: this.totalCampaigns,
      deliverables: this.totalDeliverables,
      payments: this.totalPaymentRecords
    };
    return counts[this.activeSection] || 0;
  }

  get workspaceRecordCaption() {
    const visibleCount = this.workspaceRecords.length;
    const totalCount = this.workspaceRecordCount;
    return `Showing ${visibleCount} of ${totalCount} records`;
  }

  get emptyWorkspaceTitle() {
    return `No ${this.viewHeading.toLowerCase()} to show`;
  }

  get emptyWorkspaceMessage() {
    return "Records you can access will appear here when they are available.";
  }

  get activeObjectApiName() {
    const objectNames = {
      requests: "Collaboration_Request__c",
      campaigns: "Campaign__c",
      deliverables: "Deliverable__c",
      payments: "Payment__c"
    };
    return objectNames[this.activeSection];
  }

  async loadDashboard() {
    this.isLoading = true;
    this.errorMessage = "";

    try {
      const data = await getDashboardData();
      this.totalRequests = data.totalRequests;
      this.newRequests = data.newRequests;
      this.activeCampaigns = data.activeCampaigns;
      this.completedCampaigns = data.completedCampaigns;
      this.totalPaymentsReceived = data.totalPaymentsReceived;
      this.receivedPaymentCount = data.receivedPaymentCount;
      this.pendingPayments = data.pendingPayments;
      this.pendingPaymentCount = data.pendingPaymentCount;
      this.currencyIsoCode = data.currencyIsoCode;
      this.totalDeliverables = data.totalDeliverables;
      this.totalPaymentRecords = data.totalPaymentRecords;
      this.totalCampaigns = data.totalCampaigns;
      this.recentRequests = (data.recentRequests || []).map((request) => ({
        ...request,
        displayTitle: request.campaignTitle || request.name,
        displayDate: this.formatDate(request.requestDate),
        statusClass: this.getStatusClass(request.status),
        relatedRecord: request.name || "Collaboration request",
        details:
          [request.collaborationType, request.platform]
            .filter(Boolean)
            .join(" / ") || "Creator collaboration",
        amountLabel: "-"
      }));
      this.recentCampaigns = (data.recentCampaigns || []).map((campaign) => ({
        ...campaign,
        displayStartDate: this.formatDate(campaign.startDate),
        displayEndDate: this.formatDate(campaign.endDate),
        statusClass: this.getStatusClass(campaign.status),
        displayTitle: campaign.name,
        relatedRecord: "Campaign",
        details: `Starts ${this.formatDate(campaign.startDate)}`,
        displayDate: this.formatDate(campaign.endDate),
        amountLabel: this.formatCurrency(campaign.agreedAmount)
      }));
      this.recentDeliverables = (data.recentDeliverables || []).map(
        (deliverable) => ({
          ...deliverable,
          displayTitle: deliverable.name,
          relatedRecord: deliverable.campaignName || "Campaign",
          details:
            [deliverable.contentType, deliverable.platform]
              .filter(Boolean)
              .join(" / ") || "Deliverable",
          displayDate: this.formatDate(deliverable.dueDate),
          amountLabel: "-",
          statusClass: this.getStatusClass(deliverable.status)
        })
      );
      this.recentPayments = (data.recentPayments || []).map((payment) => ({
        ...payment,
        displayTitle: payment.name,
        relatedRecord: payment.campaignName || "Campaign",
        details: payment.paymentType || "Campaign payment",
        displayDate: this.formatDate(
          payment.paymentDate || payment.expectedPaymentDate
        ),
        amountLabel: this.formatCurrency(payment.amount),
        statusClass: this.getStatusClass(payment.status)
      }));
      this.hasLoaded = true;
    } catch (error) {
      this.errorMessage =
        error?.body?.message ||
        error?.message ||
        "Please try again. If the problem continues, contact your site administrator.";
    } finally {
      this.isLoading = false;
    }
  }

  formatDate(value) {
    if (!value) {
      return "-";
    }

    return new Intl.DateTimeFormat(undefined, {
      year: "numeric",
      month: "short",
      day: "numeric",
      timeZone: "UTC"
    }).format(new Date(`${value}T00:00:00Z`));
  }

  formatCurrency(value) {
    if (value === null || value === undefined) {
      return "-";
    }
    return new Intl.NumberFormat(undefined, {
      style: "currency",
      currency: this.currencyIsoCode || "USD",
      maximumFractionDigits: 2
    }).format(value);
  }

  getStatusClass(status) {
    const statusToken = (status || "unknown")
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/(^-|-$)/g, "");
    return `status-badge status-${statusToken}`;
  }

  handleRefresh() {
    this.loadDashboard();
  }

  handleSectionChange(event) {
    const section = event.currentTarget.dataset.section;
    if (WORKSPACE_ITEMS.some((item) => item.section === section)) {
      this.activeSection = section;
    }
  }

  handleObjectNavigation(event) {
    const objectApiName = event.currentTarget.dataset.objectApiName;
    if (!objectApiName) {
      return;
    }

    this[NavigationMixin.Navigate]({
      type: "standard__objectPage",
      attributes: {
        objectApiName,
        actionName: "list"
      }
    });
  }

  handleRecordNavigation(event) {
    const recordId = event.currentTarget.dataset.recordId;
    if (!recordId) {
      return;
    }

    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId,
        actionName: "view"
      }
    });
  }
}
