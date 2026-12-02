/**
 * Makes an outbound SOAP callout to the external billing service when an
 * accessibility project is completed, then marks the project Complete.
 *
 * Credentials are injected from a Named Credential via Apex merge fields,
 * so no secret is stored in source.
 */
global class AccessibilityProjectBilling {

    @future(callout=true)
    public static void callBillingService(String projectId, Decimal billingAmount) {
        String username = '{!$Credential.BillingServiceCredential.username}';
        String password = '{!$Credential.BillingServiceCredential.password}';
        Double amount = billingAmount != null ? billingAmount.doubleValue() : 0.0;

        // The WSDL wraps the operation inputs in a single 'project' element,
        // so the generated proxy takes one object, not four scalars.
        BillingServiceProxy.project req = new BillingServiceProxy.project();
        req.username = username;
        req.password = password;
        req.projectid = projectId;
        req.billAmount = amount;

        BillingServiceProxy.InvoicesPortSoap11 invoicePort = new BillingServiceProxy.InvoicesPortSoap11();
        String responseStatus = invoicePort.billProject(req);

        if (responseStatus == 'OK' && String.isNotBlank(projectId)) {
            Accessibility_Project__c proj = new Accessibility_Project__c(
                Id = projectId,
                Status__c = 'Complete'
            );
            update proj;
        }
    }
}
