public with sharing class BrandCollaborationController {

    // Input wrapper for collaboration request form
    public class CollaborationRequestInput {
        @AuraEnabled public String companyName { get; set; }
        @AuraEnabled public String brandEmail { get; set; }
        @AuraEnabled public String phoneNumber { get; set; }
        @AuraEnabled public String website { get; set; }
        @AuraEnabled public String industry { get; set; }
        @AuraEnabled public String campaignTitle { get; set; }
        @AuraEnabled public String collaborationType { get; set; }
        @AuraEnabled public String platform { get; set; }
        @AuraEnabled public Decimal proposedBudget { get; set; }
        @AuraEnabled public Date proposedDeadline { get; set; }
        @AuraEnabled public String description { get; set; }
    }

    // Response wrapper
    public class SubmissionResult {
        @AuraEnabled public Id brandId { get; set; }
        @AuraEnabled public Id requestId { get; set; }
        @AuraEnabled public String message { get; set; }
    }

    // --------------------------------------------------
    // 1. BRAND REGISTRATION
    // Used by brandRegistrationForm LWC
    // --------------------------------------------------
@AuraEnabled
public static Id registerBrand(
    String brandName,
    String email,
    String phoneNumber,
    String industry,
    String website,
    String description
) {
    try {
        if (String.isBlank(brandName) || String.isBlank(email)) {
            throw new AuraHandledException(
                'Brand name and email are required.'
            );
        }
        Brand__c brand = new Brand__c(
            Name = brandName.trim(),
            Brand_Email__c = email.trim(),
            Phone_Number__c = phoneNumber,
            Industry__c = industry,
            Website__c = website,
            Description__c = description
        );

        insert brand;

        System.debug('Brand successfully created. Record Id: ' + brand.Id);

        return brand.Id;

    } catch (AuraHandledException e) {
        throw e;

    } catch (DmlException e) {
        System.debug(
            LoggingLevel.ERROR,
            'Brand DML Error: ' + e.getDmlMessage(0)
        );

        throw new AuraHandledException(
            'Brand creation failed: ' + e.getDmlMessage(0)
        );

    } catch (Exception e) {
        System.debug(
            LoggingLevel.ERROR,
            'Brand Registration Error: ' + e.getMessage()
        );

        throw new AuraHandledException(
            'Brand registration failed: ' + e.getMessage()
        );
    }
}


    // --------------------------------------------------
    // 2. COLLABORATION REQUEST SUBMISSION
    // --------------------------------------------------

    @AuraEnabled
    public static SubmissionResult submitCollaborationRequest(
        CollaborationRequestInput inputData
    ) {
        if (inputData == null) {
            throw new AuraHandledException(
                'Please provide the required information.'
            );
        }

        if (
            String.isBlank(inputData.companyName) ||
            String.isBlank(inputData.brandEmail) ||
            String.isBlank(inputData.campaignTitle) ||
            String.isBlank(inputData.collaborationType) ||
            String.isBlank(inputData.platform)
        ) {
            throw new AuraHandledException(
                'Please complete all required fields.'
            );
        }

        if (
            inputData.proposedBudget != null &&
            inputData.proposedBudget < 0
        ) {
            throw new AuraHandledException(
                'Proposed budget cannot be negative.'
            );
        }

        Savepoint sp = Database.setSavepoint();

        try {
            Brand__c brand;

            List<Brand__c> existingBrands = [
                SELECT Id, Name, Brand_Email__c
                FROM Brand__c
                WHERE Brand_Email__c = :inputData.brandEmail
                LIMIT 1
            ];

            if (!existingBrands.isEmpty()) {
                brand = existingBrands[0];
            } else {
                brand = new Brand__c(
                    Name = inputData.companyName,
                    Brand_Email__c = inputData.brandEmail,
                    Phone_Number__c = inputData.phoneNumber,
                    Website__c = inputData.website,
                    Industry__c = inputData.industry
                );

                insert brand;
            }

            Collaboration_Request__c requestRecord =
                new Collaboration_Request__c(
                    Brand__c = brand.Id,
                    Request_Date__c = Date.today(),
                    Campaign_Title__c = inputData.campaignTitle,
                    Collaboration_Type__c = inputData.collaborationType,
                    Platform__c = inputData.platform,
                    Proposed__c = inputData.proposedBudget,
                    Proposed_Deadline__c = inputData.proposedDeadline,
                    Description__c = inputData.description,
                    Requested_Status__c = 'New'
                );

            insert requestRecord;

            SubmissionResult result = new SubmissionResult();
            result.brandId = brand.Id;
            result.requestId = requestRecord.Id;
            result.message = 'Collaboration request submitted successfully.';

            return result;

        } catch (Exception e) {
            Database.rollback(sp);

            throw new AuraHandledException(
                'Unable to submit your collaboration request. Please try again.'
            );
        }
    }

    // --------------------------------------------------
    // 3. EXPERIENCE CLOUD SUBMISSION
    // --------------------------------------------------

    @AuraEnabled
    public static Id submitFromSite(
        String companyName,
        String brandEmail,
        String phoneNumber,
        String website,
        String industry,
        String campaignTitle,
        String collaborationType,
        String platform,
        Decimal proposedBudget,
        Date proposedDeadline,
        String description
    ) {
        CollaborationRequestInput inputData =
            new CollaborationRequestInput();

        inputData.companyName = companyName;
        inputData.brandEmail = brandEmail;
        inputData.phoneNumber = phoneNumber;
        inputData.website = website;
        inputData.industry = industry;
        inputData.campaignTitle = campaignTitle;
        inputData.collaborationType = collaborationType;
        inputData.platform = platform;
        inputData.proposedBudget = proposedBudget;
        inputData.proposedDeadline = proposedDeadline;
        inputData.description = description;

        SubmissionResult result =
            submitCollaborationRequest(inputData);

        return result.requestId;
    }
}