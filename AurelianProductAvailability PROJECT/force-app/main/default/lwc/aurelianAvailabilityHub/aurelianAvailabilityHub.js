import { LightningElement, api } from 'lwc';
import { getProductCollection } from 'commerce/productApi';
import {
    addItemToCart,
    refreshCartSummary
} from 'commerce/cartApi';

import getAvailability from
    '@salesforce/apex/AurelianAvailabilityController.getAvailability';

export default class AurelianAvailabilityHub extends LightningElement {

    _recordId;
    _isConnected = false;

    availability;
    products = [];
    errorMessage;
    isLoading = false;

    connectedCallback() {
        this._isConnected = true;
        this.loadAvailability();
    }

    @api
    get recordId() {
        return this._recordId;
    }

    set recordId(value) {
        if (value !== this._recordId) {
            this._recordId = value;

            if (this._isConnected) {
                this.loadAvailability();
            }
        }
    }

    get hasProducts() {
        return this.products.length > 0;
    }

    async loadAvailability() {
        this.isLoading = true;
        this.errorMessage = undefined;

        try {
            const result = await getAvailability({
                accountId: this._recordId || null
            });

            this.availability = result;

            this.products = (result.products || []).map((product) => ({
                ...product,
                statusLabel: this.getStatusLabel(product.status),
                statusClass: this.getStatusClass(product.status),
                hasRestockDate: Boolean(product.restockDate),
                formattedRestockDate: this.formatDate(product.restockDate),
                requestedQuantity: 1,
                isAddingToCart: false,
                isOutOfStock: Number(product.availableQuantity) <= 0,
                isCartDisabled:
                product.isAddingToCart ||
                Number(product.availableQuantity) <= 0,
                cartButtonLabel:
                    Number(product.availableQuantity) <= 0
                        ? 'Rupture de stock'
                        : 'Ajouter au panier',
                cartMessage: null,
                cartMessageClass: null
            }));
                await this.loadCommerceProducts();

        } catch (error) {
            this.availability = undefined;
            this.products = [];

            this.errorMessage =
                error?.body?.message ||
                error?.message ||
                'Une erreur inattendue est survenue.';

            console.error(
                'Aurelian Availability Hub error:',
                JSON.stringify(error)
            );

        } finally {
            this.isLoading = false;
        }
    }

    async loadCommerceProducts() {
    const productIds = this.products
        .map((product) => product.salesforceProductId)
        .filter(Boolean);

    if (productIds.length === 0) {
        return;
    }

    try {
        const commerceResponse = await getProductCollection({
            ids: productIds,
            effectiveAccountId: this.availability?.accountId
        });

        const commerceProductsById = new Map(
            (commerceResponse.products || []).map((product) => [
                product.id,
                product
            ])
        );

        this.products = this.products.map((product) => {
            const commerceProduct = commerceProductsById.get(
                product.salesforceProductId
            );

            const defaultImage = commerceProduct?.defaultImage;

            return {
                ...product,
                imageUrl: defaultImage?.url || null,
                imageAlt:
                    defaultImage?.alternateText ||
                    product.productName,
                hasImage: Boolean(defaultImage?.url)
            };
        });

    } catch (error) {
        console.error(
            'AURELIAN COMMERCE ERROR =>',
            error
        );
    }
}
    formatDate(dateValue) {
    if (!dateValue) {
        return null;
    }

    return new Intl.DateTimeFormat('fr-FR', {
        day: '2-digit',
        month: 'long',
        year: 'numeric',
        timeZone: 'UTC'
    }).format(new Date(`${dateValue}T00:00:00Z`));
}


    get totalProducts() {
    return this.products.length;
}

get totalAvailableQuantity() {
    return this.products.reduce(
        (total, product) =>
            total + Number(product.availableQuantity || 0),
        0
    );
}

get lowStockCount() {
    return this.products.filter(
        (product) => product.status === 'LOW_STOCK'
    ).length;
}

get outOfStockCount() {
    return this.products.filter(
        (product) => product.status === 'OUT_OF_STOCK'
    ).length;
}


handleQuantityChange(event) {
    const sku = event.currentTarget.dataset.sku;
    const requestedQuantity = Number(event.detail.value);

    this.products = this.products.map((product) =>
        product.sku === sku
            ? {
                ...product,
                requestedQuantity,
                cartMessage: null,
                cartMessageClass: null
            }
            : product
    );
}

async handleAddToCart(event) {
    const sku = event.currentTarget.dataset.sku;

    const selectedProduct = this.products.find(
        (product) => product.sku === sku
    );

    if (!selectedProduct) {
        return;
    }

    const quantity = Number(
        selectedProduct.requestedQuantity || 0
    );

    if (quantity <= 0) {
        this.updateCartState(sku, {
            cartMessage:
                'Saisissez une quantité supérieure à zéro.',
            cartMessageClass:
                'cart-message cart-error'
        });

        return;
    }

    if (
        quantity >
        Number(selectedProduct.availableQuantity || 0)
    ) {
        this.updateCartState(sku, {
            cartMessage:
                `Stock disponible : ${selectedProduct.availableQuantity}.`,
            cartMessageClass:
                'cart-message cart-error'
        });

        return;
    }

    if (
        quantity >
        Number(selectedProduct.maximumOrderQuantity || 0)
    ) {
        this.updateCartState(sku, {
            cartMessage:
                `Quantité maximale autorisée : ${selectedProduct.maximumOrderQuantity}.`,
            cartMessageClass:
                'cart-message cart-error'
        });

        return;
    }

    if (!selectedProduct.salesforceProductId) {
        this.updateCartState(sku, {
            cartMessage:
                'Le produit Salesforce est introuvable.',
            cartMessageClass:
                'cart-message cart-error'
        });

        return;
    }

    this.updateCartState(sku, {
        isAddingToCart: true,
        cartMessage: null,
        cartMessageClass: null
    });

    try {
        await addItemToCart(
            selectedProduct.salesforceProductId,
            quantity
        );

        await refreshCartSummary();

        this.updateCartState(sku, {
            isAddingToCart: false,
            cartMessage:
                `${quantity} unité(s) ajoutée(s) au panier.`,
            cartMessageClass:
                'cart-message cart-success'
        });

    } catch (error) {
        console.error(
            'AURELIAN ADD TO CART ERROR =>',
            error
        );

        this.updateCartState(sku, {
            isAddingToCart: false,
            cartMessage:
                error?.body?.message ||
                error?.message ||
                'Impossible d’ajouter le produit au panier.',
            cartMessageClass:
                'cart-message cart-error'
        });
    }
}

updateCartState(sku, changes) {
    this.products = this.products.map((product) =>
        product.sku === sku
            ? {
                ...product,
                ...changes
            }
            : product
    );
}

getReservationErrorMessage(result) {
    const messages = {
        INVALID_REQUEST:
            'La demande de réservation est invalide.',
        UNKNOWN_BUYER:
            'Le Buyer Account est inconnu de l’ERP.',
        UNKNOWN_PRODUCT:
            'Le produit est inconnu de l’ERP.',
        INSUFFICIENT_STOCK:
            `Stock insuffisant. Quantité disponible : ${
                result.availableQuantity || 0
            }.`,
        MAXIMUM_ORDER_QUANTITY_EXCEEDED:
            `Quantité maximale autorisée : ${
                result.maximumOrderQuantity || 0
            }.`
    };

    return (
        messages[result.reason] ||
        result.message ||
        'La réservation a été refusée par l’ERP.'
    );
}

    handleRefresh() {
        this.loadAvailability();
    }




    getStatusLabel(status) {
        const labels = {
            AVAILABLE: 'Disponible',
            LOW_STOCK: 'Stock faible',
            OUT_OF_STOCK: 'Rupture de stock'
        };

        return labels[status] || status;
    }

    getStatusClass(status) {
        const classes = {
            AVAILABLE: 'slds-badge slds-theme_success',
            LOW_STOCK: 'slds-badge slds-theme_warning',
            OUT_OF_STOCK: 'slds-badge slds-theme_error'
        };

        return classes[status] || 'slds-badge';
    }

    renderedCallback() {
    this.template
        .querySelectorAll('.product-card')
        .forEach((card) => {
            card.onmousemove = (event) => {
                const rect = card.getBoundingClientRect();

                card.style.setProperty(
                    '--mouse-x',
                    `${event.clientX - rect.left}px`
                );

                card.style.setProperty(
                    '--mouse-y',
                    `${event.clientY - rect.top}px`
                );
            };
        });
}


}