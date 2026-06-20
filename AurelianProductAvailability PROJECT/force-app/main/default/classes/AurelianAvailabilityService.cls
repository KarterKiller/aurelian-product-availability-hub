public with sharing class AurelianAvailabilityService {

    private static final String NAMED_CREDENTIAL = 'callout:Aurelian_ERP_API';

    public static String getAvailability(String buyerCode) {

        if (String.isBlank(buyerCode)) {
            throw new AuraHandledException('Le Buyer Code est obligatoire.');
        }

        String encodedBuyerCode = EncodingUtil.urlEncode(
            buyerCode.trim(),
            'UTF-8'
        );

        HttpRequest request = new HttpRequest();

        request.setEndpoint(
            NAMED_CREDENTIAL +
            '/product-availability?buyerCode=' +
            encodedBuyerCode
        );

        request.setMethod('GET');
        request.setTimeout(20000);
        request.setHeader('Accept', 'application/json');

        // Utile uniquement pour les tests avec ngrok Free
        request.setHeader('ngrok-skip-browser-warning', 'true');

        try {
            HttpResponse response = new Http().send(request);

            System.debug('Aurelian API status: ' + response.getStatusCode());
            System.debug('Aurelian API response: ' + response.getBody());

            if (
                response.getStatusCode() >= 200 &&
                response.getStatusCode() < 300
            ) {
                return response.getBody();
            }

            throw new AuraHandledException(
                'Erreur ERP : HTTP ' +
                response.getStatusCode() +
                ' - ' +
                response.getBody()
            );

        } catch (CalloutException ex) {

            System.debug(
                LoggingLevel.ERROR,
                'Aurelian API callout error: ' + ex.getMessage()
            );

            throw new AuraHandledException(
                'Impossible de contacter le système ERP.'
            );
        }
    }

    public static String createReservation(
    String buyerCode,
    String sku,
    Integer requestedQuantity
) {
    if (String.isBlank(buyerCode)) {
        throw new AuraHandledException(
            'Le Buyer Code est obligatoire.'
        );
    }

    if (String.isBlank(sku)) {
        throw new AuraHandledException(
            'Le SKU est obligatoire.'
        );
    }

    if (requestedQuantity == null || requestedQuantity <= 0) {
        throw new AuraHandledException(
            'La quantité demandée doit être supérieure à zéro.'
        );
    }

    Map<String, Object> requestBody = new Map<String, Object>{
        'buyerCode' => buyerCode.trim(),
        'sku' => sku.trim(),
        'requestedQuantity' => requestedQuantity
    };

    HttpRequest request = new HttpRequest();

    request.setEndpoint(
        NAMED_CREDENTIAL + '/stock-reservations'
    );

    request.setMethod('POST');
    request.setTimeout(20000);
    request.setHeader('Content-Type', 'application/json');
    request.setHeader('Accept', 'application/json');
    request.setHeader('ngrok-skip-browser-warning', 'true');
    request.setBody(JSON.serialize(requestBody));

    try {
        HttpResponse response = new Http().send(request);

        System.debug(
            'Aurelian reservation status => ' +
            response.getStatusCode()
        );

        System.debug(
            'Aurelian reservation response => ' +
            response.getBody()
        );

        if (
            response.getStatusCode() >= 200 &&
            response.getStatusCode() < 300
        ) {
            return response.getBody();
        }

        throw new AuraHandledException(
            'Erreur ERP lors de la réservation : HTTP ' +
            response.getStatusCode()
        );

    } catch (CalloutException ex) {
        System.debug(
            LoggingLevel.ERROR,
            'Aurelian reservation callout error => ' +
            ex.getMessage()
        );

        throw new AuraHandledException(
            'Impossible de contacter le système ERP pour réserver le stock.'
        );
    }
}

}