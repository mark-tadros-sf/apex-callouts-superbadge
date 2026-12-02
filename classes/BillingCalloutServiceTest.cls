/**
 * Tests for AccessibilityProjectBilling.
 *
 * Note: Status__c is a restricted picklist with only 'Submitted' and 'Complete'.
 * Inserting 'New' fails at the insert, before any callout code runs.
 */
@isTest
private class BillingCalloutServiceTest {

    @isTest
    static void testBillingCalloutSuccess() {
        Accessibility_Project__c project = new Accessibility_Project__c(
            Status__c = 'Submitted'
        );
        insert project;

        Test.setMock(WebServiceMock.class, new BillingCalloutServiceMock());

        Test.startTest();
        AccessibilityProjectBilling.callBillingService(project.Id, 1500.00);
        Test.stopTest();

        Accessibility_Project__c updatedProject = [
            SELECT Id, Status__c
            FROM Accessibility_Project__c
            WHERE Id = :project.Id
        ];
        System.assertEquals('Complete', updatedProject.Status__c);
    }

    @isTest
    static void testBillingCalloutError() {
        Accessibility_Project__c project = new Accessibility_Project__c(
            Status__c = 'Submitted'
        );
        insert project;

        Test.setMock(WebServiceMock.class, new BillingCalloutServiceMock());

        Test.startTest();
        AccessibilityProjectBilling.callBillingService(project.Id, -10.00);
        Test.stopTest();

        Accessibility_Project__c updatedProject = [
            SELECT Id, Status__c
            FROM Accessibility_Project__c
            WHERE Id = :project.Id
        ];
        System.assertEquals('Submitted', updatedProject.Status__c);
    }

    @isTest
    static void testBillingCalloutNullAmount() {
        Accessibility_Project__c project = new Accessibility_Project__c(
            Status__c = 'Submitted'
        );
        insert project;

        Test.setMock(WebServiceMock.class, new BillingCalloutServiceMock());

        Test.startTest();
        AccessibilityProjectBilling.callBillingService(project.Id, null);
        Test.stopTest();

        Accessibility_Project__c updatedProject = [
            SELECT Id, Status__c
            FROM Accessibility_Project__c
            WHERE Id = :project.Id
        ];
        System.assertEquals('Complete', updatedProject.Status__c);
    }
}
