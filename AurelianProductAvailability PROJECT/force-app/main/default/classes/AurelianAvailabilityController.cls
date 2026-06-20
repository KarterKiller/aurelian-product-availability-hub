public with sharing class AurelianAvailabilityController {

    @AuraEnabled(cacheable=true)
    public static AvailabilityResponse getAvailability(Id accountId) {

        Id resolvedAccountId = resolveBuyerAccountId(accountId);

        List<Account> buyerAccounts = [
            SELECT Id, Name, ERP_Buyer_Code__c
            FROM Account
            WHERE Id = :resolvedAccountId
            WITH USER_MODE
            LIMIT 1
        ];

        if (buyerAccounts.isEmpty()) {
            throw new AuraHandledException(
                'Le Buyer Account est introuvable ou inaccessible.'
            );
        }

        Account buyerAccount = buyerAccounts[0];

        if (String.isBlank(buyerAccount.ERP_Buyer_Code__c)) {
            throw new AuraHandledException(
                'Aucun ERP Buyer Code n’est renseigné sur ce compte.'
            );
        }

        String jsonResponse =
            AurelianAvailabilityService.getAvailability(
                buyerAccount.ERP_Buyer_Code__c
            );

        try {
            AvailabilityResponse availability =
                (AvailabilityResponse) JSON.deserialize(
                    jsonResponse,
                    AvailabilityResponse.class
                );

            if (availability == null) {
                throw new AuraHandledException(
                    'La réponse ERP est vide.'
                );
            }

            availability.accountId = buyerAccount.Id;
            availability.salesforceAccountName = buyerAccount.Name;

            attachSalesforceProductIds(availability.products);

            return availability;

        } catch (JSONException ex) {

            System.debug(
                LoggingLevel.ERROR,
                'Erreur de désérialisation : ' + ex.getMessage()
            );

            throw new AuraHandledException(
                'La réponse reçue depuis l’ERP est invalide.'
            );
        }
    }

    @AuraEnabled
public static ReservationResponse createReservation(
    Id accountId,
    String sku,
    Integer requestedQuantity
) {
    Id resolvedAccountId = resolveBuyerAccountId(accountId);

    List<Account> buyerAccounts = [
        SELECT Id, Name, ERP_Buyer_Code__c
        FROM Account
        WHERE Id = :resolvedAccountId
        WITH USER_MODE
        LIMIT 1
    ];

    if (buyerAccounts.isEmpty()) {
        throw new AuraHandledException(
            'Le Buyer Account est introuvable ou inaccessible.'
        );
    }

    Account buyerAccount = buyerAccounts[0];

    if (String.isBlank(buyerAccount.ERP_Buyer_Code__c)) {
        throw new AuraHandledException(
            'Aucun ERP Buyer Code n’est renseigné sur ce compte.'
        );
    }

    String jsonResponse =
        AurelianAvailabilityService.createReservation(
            buyerAccount.ERP_Buyer_Code__c,
            sku,
            requestedQuantity
        );

    try {
        ReservationResponse reservation =
            (ReservationResponse) JSON.deserialize(
                jsonResponse,
                ReservationResponse.class
            );

        if (reservation == null) {
            throw new AuraHandledException(
                'La réponse de réservation ERP est vide.'
            );
        }

        return reservation;

    } catch (JSONException ex) {
        System.debug(
            LoggingLevel.ERROR,
            'Erreur de désérialisation de la réservation : ' +
            ex.getMessage()
        );

        throw new AuraHandledException(
            'La réponse de réservation ERP est invalide.'
        );
    }
}

    private static void attachSalesforceProductIds(
        List<ProductAvailability> availabilityProducts
    ) {
        if (
            availabilityProducts == null ||
            availabilityProducts.isEmpty()
        ) {
            return;
        }

        Set<String> skus = new Set<String>();

        for (ProductAvailability product : availabilityProducts) {
            if (!String.isBlank(product.sku)) {
                skus.add(product.sku);
            }
        }

        if (skus.isEmpty()) {
            return;
        }

        Map<String, Id> productIdsBySku = new Map<String, Id>();

        for (Product2 product : [
            SELECT Id, ProductCode
            FROM Product2
            WHERE ProductCode IN :skus
            AND IsActive = true
            WITH USER_MODE
        ]) {
            productIdsBySku.put(
                product.ProductCode,
                product.Id
            );
        }

        for (ProductAvailability product : availabilityProducts) {
            product.salesforceProductId =
                productIdsBySku.get(product.sku);
        }
    }

    private static Id resolveBuyerAccountId(
        Id requestedAccountId
    ) {
        User runningUser = [
            SELECT ContactId, Contact.AccountId
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

        // Pour un utilisateur Experience Cloud,
        // on impose le Buyer Account de son Contact.
        if (runningUser.ContactId != null) {

            if (
                runningUser.Contact == null ||
                runningUser.Contact.AccountId == null
            ) {
                throw new AuraHandledException(
                    'Votre utilisateur n’est rattaché à aucun Buyer Account.'
                );
            }

            return runningUser.Contact.AccountId;
        }

        // Pour un utilisateur Salesforce interne,
        // on utilise l’Account affiché.
        if (requestedAccountId == null) {
            throw new AuraHandledException(
                'Le Buyer Account est obligatoire.'
            );
        }

        return requestedAccountId;
    }

    public class AvailabilityResponse {

        @AuraEnabled
        public Id accountId { get; set; }

        @AuraEnabled
        public String lastSyncDate { get; set; }

        @AuraEnabled
        public String salesforceAccountName { get; set; }

        @AuraEnabled
        public String buyerCode { get; set; }

        @AuraEnabled
        public String buyerName { get; set; }

        @AuraEnabled
        public String currencyCode { get; set; }

        @AuraEnabled
        public List<ProductAvailability> products { get; set; }
    }

    public class ProductAvailability {

        @AuraEnabled
        public Id salesforceProductId { get; set; }

        @AuraEnabled
        public String sku { get; set; }

        @AuraEnabled
        public String productName { get; set; }

        @AuraEnabled
        public String description { get; set; }

        @AuraEnabled
        public Integer globalStock { get; set; }

        @AuraEnabled
        public Integer reservedQuantity { get; set; }

        @AuraEnabled
        public Integer availableQuantity { get; set; }

        @AuraEnabled
        public Integer maximumOrderQuantity { get; set; }

        @AuraEnabled
        public Decimal unitPrice { get; set; }

        @AuraEnabled
        public String warehouse { get; set; }

        @AuraEnabled
        public String status { get; set; }

        @AuraEnabled
        public Integer estimatedDeliveryDays { get; set; }

        @AuraEnabled
        public Date restockDate { get; set; }
    }

    public class ReservationResponse {

    @AuraEnabled
    public String status { get; set; }

    @AuraEnabled
    public String reservationId { get; set; }

    @AuraEnabled
    public String buyerCode { get; set; }

    @AuraEnabled
    public String sku { get; set; }

    @AuraEnabled
    public Integer reservedQuantity { get; set; }

    @AuraEnabled
    public Integer previousAvailableQuantity { get; set; }

    @AuraEnabled
    public Integer remainingAvailableQuantity { get; set; }

    @AuraEnabled
    public Integer availableQuantity { get; set; }

    @AuraEnabled
    public Integer maximumOrderQuantity { get; set; }

    @AuraEnabled
    public String warehouse { get; set; }

    @AuraEnabled
    public Integer estimatedDeliveryDays { get; set; }

    @AuraEnabled
    public String reason { get; set; }

    @AuraEnabled
    public String message { get; set; }
}
}
