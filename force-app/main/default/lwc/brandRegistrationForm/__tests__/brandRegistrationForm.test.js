import { createElement } from "@lwc/engine-dom";
import BrandRegistrationForm from "c/brandRegistrationForm";
import registerBrand from "@salesforce/apex/BrandCollaborationController.registerBrand";

jest.mock(
  "@salesforce/apex/BrandCollaborationController.registerBrand",
  () => ({ default: jest.fn() }),
  { virtual: true }
);

describe("c-brand-registration-form", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  function createForm() {
    const element = createElement("c-brand-registration-form", {
      is: BrandRegistrationForm
    });
    document.body.appendChild(element);
    return element;
  }

  function setFieldValue(element, field, value) {
    const control = element.shadowRoot.querySelector(`[data-field="${field}"]`);
    control.value = value;
    control.reportValidity = () => true;
    control.dispatchEvent(new CustomEvent("change"));
    return control;
  }

  async function submitForm(element) {
    const form = element.shadowRoot.querySelector("form");
    element.shadowRoot
      .querySelectorAll(
        "lightning-input, lightning-combobox, lightning-textarea"
      )
      .forEach((control) => {
        control.reportValidity = () => true;
      });
    form.dispatchEvent(
      new CustomEvent("submit", { bubbles: true, cancelable: true })
    );
    await Promise.resolve();
    await Promise.resolve();
  }

  it("renders only the brand registration fields", () => {
    const element = createForm();

    expect(element.shadowRoot.querySelector("h1").textContent).toBe(
      "Register your brand"
    );
    expect(
      element.shadowRoot.querySelector('[data-field="brandName"]').label
    ).toBe("Brand Name");
    expect(
      element.shadowRoot.querySelector('[data-field="brandName"]').value
    ).toBe("");
    expect(element.shadowRoot.querySelector('[data-field="email"]').type).toBe(
      "email"
    );
    expect(
      element.shadowRoot.querySelector('[data-field="industry"]').options
    ).toHaveLength(4);
    expect(
      element.shadowRoot.querySelector('[data-field="campaignTitle"]')
    ).toBeNull();
  });

  it("submits the entered values and clears the form after success", async () => {
    registerBrand.mockResolvedValue("a0X000000000001AAA");
    const element = createForm();
    setFieldValue(element, "brandName", "Northstar");
    setFieldValue(element, "email", "hello@northstar.example");
    setFieldValue(element, "industry", "Tech & devices");

    await submitForm(element);

    expect(registerBrand).toHaveBeenCalledWith({
      brandName: "Northstar",
      email: "hello@northstar.example",
      phoneNumber: "",
      industry: "Tech & devices",
      website: "",
      description: ""
    });
    expect(
      element.shadowRoot.querySelector(".form-message_success").textContent
    ).toContain("submitted successfully");
    expect(
      element.shadowRoot.querySelector('[data-field="brandName"]').value
    ).toBe("");
  });

  it("keeps entered values and shows the server error on failure", async () => {
    registerBrand.mockRejectedValue({
      body: { message: "Registration is unavailable." }
    });
    const element = createForm();
    setFieldValue(element, "brandName", "Northstar");
    setFieldValue(element, "email", "hello@northstar.example");
    setFieldValue(element, "industry", "Tech & devices");

    await submitForm(element);

    expect(
      element.shadowRoot.querySelector(".form-message_error").textContent
    ).toContain("Registration is unavailable.");
    expect(
      element.shadowRoot.querySelector('[data-field="brandName"]').value
    ).toBe("Northstar");
  });
});
