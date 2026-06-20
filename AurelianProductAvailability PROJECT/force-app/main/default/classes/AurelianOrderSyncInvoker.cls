public with sharing class AurelianOrderSyncInvoker {

    public class Request {
        @InvocableVariable(required=true)
        public Id orderId;
    }

    @InvocableMethod(label='Sync Aurelian Order to ERP')
    public static void syncOrders(List<Request> requests) {
        for (Request request : requests) {
            if (request.orderId != null) {
                System.enqueueJob(
                    new AurelianOrderSyncJob(request.orderId)
                );
            }
        }
    }
}