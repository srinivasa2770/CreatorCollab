import { createElement } from "@lwc/engine-dom";
import BrandLandingPage from "c/brandLandingPage";

describe("c-brand-landing-page", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("renders only the centered brand registration form", () => {
    const element = createElement("c-brand-landing-page", {
      is: BrandLandingPage
    });
    document.body.appendChild(element);

    expect(
      element.shadowRoot.querySelectorAll("c-brand-registration-form")
    ).toHaveLength(1);
    expect(element.shadowRoot.querySelector("header")).toBeNull();
    expect(element.shadowRoot.querySelector("nav")).toBeNull();
    expect(element.shadowRoot.querySelector("footer")).toBeNull();
    expect(element.shadowRoot.querySelector("h1")).toBeNull();
  });
});
