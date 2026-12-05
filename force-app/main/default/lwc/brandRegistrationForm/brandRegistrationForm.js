
import { LightningElement } from 'lwc';
import registerBrand from '@salesforce/apex/BrandCollaborationController.registerBrand';

const INDUSTRY_OPTIONS = [
    { label: 'Tech & devices', value: 'Tech & devices' },
    { label: 'Fashion', value: 'Fashion' },
    { label: 'Food', value: 'Food' },
    { label: 'Others', value: 'Others' }
];

export default class BrandRegistrationForm extends LightningElement {
    brandName = '';
    email = '';
    phoneNumber = '';
    industry = '';
    website = '';
    description = '';

    isSubmitting = false;
    message = '';
    messageClass = '';
    messageRole = 'status';

    industryOptions = INDUSTRY_OPTIONS;

    get submitLabel() {
        return this.isSubmitting
            ? 'Submitting...'
            : 'Submit Registration';
    }

    handleChange(event) {
        const field = event.target.dataset.field;

        if (field) {
            this[field] = event.target.value;
        }

        this.message = '';
    }

    async handleSubmit(event) {
        event.preventDefault();

        if (this.isSubmitting) {
            return;
        }

        const fields = this.template.querySelectorAll(
            'lightning-input, lightning-combobox, lightning-textarea'
        );

        const isValid = Array.from(fields).reduce(
            (validSoFar, field) =>
                field.reportValidity() && validSoFar,
            true
        );

        if (!isValid) {
            return;
        }

        this.isSubmitting = true;
        this.message = '';

        try {
            await registerBrand({
                brandName: this.brandName,
                email: this.email,
                phoneNumber: this.phoneNumber,
                industry: this.industry,
                website: this.website,
                description: this.description
            });

            this.clearForm();

            this.setMessage(
                'Your brand registration was submitted successfully.',
                'success'
            );

        } catch (error) {
            this.setMessage(
                error?.body?.message ||
                'We could not submit your registration. Please try again.',
                'error'
            );

        } finally {
            this.isSubmitting = false;
        }
    }

    clearForm() {
        this.brandName = '';
        this.email = '';
        this.phoneNumber = '';
        this.industry = '';
        this.website = '';
        this.description = '';
    }

    setMessage(message, type) {
        this.message = message;
        this.messageClass = `form-message form-message_${type}`;
        this.messageRole = type === 'error' ? 'alert' : 'status';
    }
}
