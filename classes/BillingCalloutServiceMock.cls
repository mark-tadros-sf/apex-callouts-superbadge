/**
 * WebServiceMock implementation for the billing SOAP callout.
 * A SOAP callout is mocked with WebServiceMock, not HttpCalloutMock.
 *
 * Returns status 'ERROR' when the requested amount is negative, otherwise 'OK',
 * so a single mock can drive success, error and null-amount tests.
 */
@isTest
global class BillingCalloutServiceMock implements WebServiceMock {

    global void doInvoke(
        Object stub,
        Object request,
        Map<String, Object> response,
        String endpoint,
        String soapAction,
        String requestName,
        String responseNS,
        String responseName,
        String responseType
    ) {
        BillingServiceProxy.billProjectResponse_element respElement =
            new BillingServiceProxy.billProjectResponse_element();

        if (request instanceof BillingServiceProxy.billProjectRequest_element) {
            BillingServiceProxy.billProjectRequest_element reqElement =
                (BillingServiceProxy.billProjectRequest_element) request;

            if (reqElement.project != null
                && reqElement.project.billAmount != null
                && reqElement.project.billAmount < 0) {
                respElement.status = 'ERROR';
            } else {
                respElement.status = 'OK';
            }
        } else {
            respElement.status = 'OK';
        }

        response.put('response_x', respElement);
    }
}
