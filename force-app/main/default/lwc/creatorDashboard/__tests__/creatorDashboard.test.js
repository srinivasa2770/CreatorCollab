import { createElement } from "@lwc/engine-dom";
import CreatorDashboard from "c/creatorDashboard";
import getDashboardData from "@salesforce/apex/CreatorDashboardController.getDashboardData";

jest.mock(
  "@salesforce/apex/CreatorDashboardController.getDashboardData",
  () => ({ default: jest.fn() }),
  { virtual: true }
);

describe("c-creator-dashboard", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  function createDashboard() {
    const element = createElement("c-creator-dashboard", {
      is: CreatorDashboard
    });
    document.body.appendChild(element);
    return element;
  }

  it("loads dashboard metrics and recent records from Apex", async () => {
    getDashboardData.mockResolvedValue({
      totalRequests: 3,
      newRequests: 1,
      activeCampaigns: 2,
      completedCampaigns: 1,
      totalCampaigns: 3,
      totalDeliverables: 1,
      totalPaymentRecords: 2,
      totalPaymentsReceived: 850,
      receivedPaymentCount: 2,
      pendingPayments: 150,
      pendingPaymentCount: 1,
      currencyIsoCode: "USD",
      recentRequests: [
        {
          id: "a01000000000001AAA",
          name: "CR-0001",
          campaignTitle: "Spring launch",
          collaborationType: "Paid Promotion",
          platform: "Instagram",
          status: "New",
          requestDate: "2026-01-15"
        }
      ],
      recentCampaigns: [
        {
          id: "a02000000000001AAA",
          name: "Spring campaign",
          status: "In Progress",
          startDate: "2026-01-10",
          endDate: "2026-02-10",
          agreedAmount: 1200
        }
      ],
      recentDeliverables: [
        {
          id: "a03000000000001AAA",
          name: "Spring launch reel",
          campaignName: "Spring campaign",
          contentType: "Reel",
          platform: "Instagram",
          dueDate: "2026-02-01",
          status: "In Progress"
        }
      ],
      recentPayments: [
        {
          id: "a04000000000001AAA",
          name: "Spring advance",
          campaignName: "Spring campaign",
          amount: 300,
          expectedPaymentDate: "2026-01-20",
          paymentType: "Advance",
          status: "Pending"
        }
      ]
    });
    const element = createDashboard();

    await Promise.resolve();
    await Promise.resolve();

    expect(getDashboardData).toHaveBeenCalledTimes(1);
    expect(
      element.shadowRoot.querySelector(".metric-card .metric-value").textContent
    ).toContain("3");
    expect(element.shadowRoot.textContent).toContain("Spring launch");
    expect(element.shadowRoot.textContent).toContain("Spring campaign");
    expect(element.shadowRoot.querySelector("h1").textContent).toBe("Overview");
    expect(
      element.shadowRoot.querySelector(".page-subtitle").textContent
    ).toContain("collaboration requests");
    expect(
      element.shadowRoot
        .querySelector(".refresh-button")
        .getAttribute("aria-label")
    ).toBe("Refresh dashboard");
    expect(element.shadowRoot.querySelector('[role="alert"]')).toBeNull();
  });

  it("shows a useful error when Apex cannot load dashboard data", async () => {
    getDashboardData.mockRejectedValue({
      body: { message: "Read access to payments is required." }
    });
    const element = createDashboard();

    await Promise.resolve();
    await Promise.resolve();

    expect(
      element.shadowRoot.querySelector('[role="alert"]').textContent
    ).toContain("Read access to payments is required.");
    expect(element.shadowRoot.querySelector(".loading-panel")).toBeNull();
  });

  it("switches each workspace link to its related live records", async () => {
    getDashboardData.mockResolvedValue({
      totalRequests: 1,
      totalCampaigns: 1,
      totalDeliverables: 1,
      totalPaymentRecords: 1,
      recentRequests: [
        {
          id: "a01000000000001AAA",
          name: "CR-0001",
          campaignTitle: "Spring launch",
          status: "New",
          requestDate: "2026-01-15"
        }
      ],
      recentCampaigns: [
        {
          id: "a02000000000001AAA",
          name: "Spring campaign",
          status: "In Progress",
          startDate: "2026-01-10",
          endDate: "2026-02-10"
        }
      ],
      recentDeliverables: [
        {
          id: "a03000000000001AAA",
          name: "Spring launch reel",
          status: "In Progress",
          dueDate: "2026-02-01"
        }
      ],
      recentPayments: [
        {
          id: "a04000000000001AAA",
          name: "Spring advance",
          amount: 300,
          status: "Pending",
          expectedPaymentDate: "2026-01-20"
        }
      ]
    });
    const element = createDashboard();

    await Promise.resolve();
    await Promise.resolve();

    async function expectWorkspaceView(section, heading, recordName) {
      element.shadowRoot.querySelector(`[data-section="${section}"]`).click();
      await Promise.resolve();

      expect(element.shadowRoot.querySelector("h1").textContent).toBe(heading);
      expect(
        element.shadowRoot.querySelector(".workspace-table").textContent
      ).toContain(recordName);
    }

    await expectWorkspaceView(
      "requests",
      "Collaboration requests",
      "Spring launch"
    );
    await expectWorkspaceView("campaigns", "Campaigns", "Spring campaign");
    await expectWorkspaceView(
      "deliverables",
      "Deliverables",
      "Spring launch reel"
    );
    await expectWorkspaceView("payments", "Payments", "Spring advance");
  });
});
