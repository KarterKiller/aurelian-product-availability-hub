public with sharing class AurelianOrderSyncJob implements Queueable, Database.AllowsCallouts {

    private Id orderId;

    public AurelianOrderSyncJob(Id orderId) {
        this.orderId = orderId;
    }

    public void execute(QueueableContext context) {

        
        Order orderRecord = [
            SELECT Id, AccountId, Account.ERP_Buyer_Code__c
            FROM Order
            WHERE Id = :orderId
            LIMIT 1
        ];

        System.debug('### OrderId => ' + orderRecord.Id);
        System.debug('### Buyer Code => ' + orderRecord.Account.ERP_Buyer_Code__c);

        List<OrderItem> orderItems = [
            SELECT Id, Quantity, Product2.ProductCode, Product2.Name
            FROM OrderItem
            WHERE OrderId = :orderId
            AND Product2.ProductCode != null
        ];

        for (OrderItem item : orderItems) {

            if (item.Product2.Name == 'Shipping Charge Product') {
                continue;
            }

            System.debug('### CALLING MULE');
            System.debug('### SKU => ' + item.Product2.ProductCode);
            System.debug('### QTY => ' + item.Quantity);


            AurelianAvailabilityService.createReservation(
                orderRecord.Account.ERP_Buyer_Code__c,
                item.Product2.ProductCode,
                Integer.valueOf(item.Quantity)
            );
        }
    }
}