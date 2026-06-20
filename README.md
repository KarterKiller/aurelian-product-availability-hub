# Aurelian Product Availability Hub

## Overview

Aurelian Product Availability Hub is an end-to-end Salesforce B2B Commerce integration project designed to demonstrate how a modern commerce platform can interact with an ERP system through MuleSoft.

The solution provides real-time product availability, automated order synchronization, and stock updates between Salesforce and an ERP system.

This project was built to simulate a real-world B2B commerce architecture commonly found in manufacturing, retail, luxury goods, and distribution industries.

---
# Screenshots

![API FLOW 1](screenshots/screenshot01.png) 
![API FLOW 2](screenshots/screenshot02.png)
![LWC](screenshots/screenshot03.png)

---

# Business Context

In a B2B environment, product inventory is usually managed by an ERP system, while customers place orders through a commerce platform.

The challenge is to ensure that:

* Product availability remains accurate
* Orders are synchronized automatically
* Inventory levels remain consistent across systems
* Business users have real-time visibility

This project addresses those requirements using Salesforce, MuleSoft and an ERP backend.

---

# Solution Architecture

```text
B2B Buyer
    │
    ▼
Salesforce B2B Commerce
    │
    ▼
Lightning Web Component
(Product Availability Hub)
    │
    ▼
Salesforce Flow
    │
    ▼
Invocable Apex
    │
    ▼
Queueable Apex
    │
    ▼
REST API
    │
    ▼
MuleSoft
    │
    ▼
Dolibarr ERP
        │
        ├── Product Catalog
        ├── Inventory Management
        ├── Order Creation
        └── Stock Movements
```

---

# Key Features

## Real-Time Product Availability

The Lightning Web Component retrieves product information directly from the ERP through MuleSoft.

Displayed information includes:

* Product SKU
* Product Name
* Product Description
* Unit Price
* Available Quantity
* Warehouse Location
* Availability Status
* Last ERP Synchronization Date

---

## Multi-Product Catalog

The portal currently supports multiple luxury watch references:

* AUR-001 Oceanis
* AUR-002 Chronos
* AUR-003 Celestia
* AUR-004 Titan
* AUR-005 Eclipse

---

## ERP-Driven Inventory

The ERP remains the single source of truth for inventory.

Salesforce does not maintain inventory quantities internally.

Inventory levels displayed in the portal are retrieved directly from the ERP.

---

## Automated Order Synchronization

When a customer completes a purchase in Salesforce B2B Commerce:

1. An Order is activated
2. A Salesforce Flow is triggered
3. An Invocable Apex action is executed
4. A Queueable Apex job performs the callout
5. MuleSoft receives the request
6. An ERP order is created automatically

---

## Automatic Inventory Reduction

After the ERP order is created:

* A stock movement is generated
* Inventory is reduced in the ERP
* Updated quantities become immediately visible in Salesforce

This guarantees consistency between the commerce platform and the ERP.

---

# Technical Stack

## Salesforce

* Salesforce B2B Commerce
* Lightning Web Components (LWC)
* Apex
* Queueable Apex
* Invocable Apex
* Flow Builder
* Named Credentials
* Experience Cloud

## Integration

* MuleSoft
* REST APIs
* JSON

## ERP

* Dolibarr ERP

---

# Salesforce Components

## Lightning Web Component

### AurelianAvailabilityHub

Responsibilities:

* Product catalog display
* Real-time inventory visualization
* Product images
* Shopping experience
* ERP synchronization display

---

## Apex

### AurelianAvailabilityController

Responsible for:

* Buyer information retrieval
* Data orchestration

### AurelianAvailabilityService

Responsible for:

* REST callouts
* MuleSoft communication

### AurelianOrderSyncInvoker

Responsible for:

* Flow integration

### AurelianOrderSyncJob

Responsible for:

* Asynchronous order synchronization
* ERP communication

---

# MuleSoft APIs

## GET /product-availability

Returns:

* Product information
* Availability
* Pricing
* ERP inventory levels

---

## POST /stock-reservations

Responsible for:

* ERP order creation
* Inventory reduction
* Reservation confirmation

---

# End-to-End Process

## Inventory Consultation

A B2B buyer accesses the portal and retrieves live inventory information from the ERP.

## Order Placement

The buyer completes a purchase through Salesforce B2B Commerce.

## Integration Execution

Salesforce automatically triggers MuleSoft through Apex and REST APIs.

## ERP Processing

The ERP creates an order and updates inventory.

## Inventory Synchronization

Updated inventory levels become immediately visible within Salesforce.

---

# Business Benefits

* Real-time inventory visibility
* ERP-driven inventory management
* Automated order synchronization
* Reduced manual operations
* Improved inventory accuracy
* Scalable integration architecture

---

# Demonstrated Skills

This project demonstrates practical experience with:

* Salesforce B2B Commerce
* Lightning Web Components
* Apex Development
* Salesforce Flows
* REST Integrations
* MuleSoft
* ERP Integrations
* Inventory Synchronization
* Event-Driven Business Processes
* Enterprise Application Architecture

---

# Future Enhancements

Potential improvements include:

* ERP Order Tracking Object
* Multi-Warehouse Management
* Product Recommendations
* Inventory Forecasting
* Event-Driven Architecture
* Platform Events Integration
* Advanced Monitoring Dashboard

---

# Author

Karim Tayassi

Salesforce Developer
Salesforce Platform Developer I Certified
MuleSoft Enthusiast
B2B Commerce & Integration Projects


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


# Aurelian Product Availability Hub

## Présentation

Aurelian Product Availability Hub est un projet de démonstration conçu pour reproduire une architecture e-commerce B2B moderne basée sur Salesforce.

L'application permet à un acheteur professionnel de consulter les disponibilités produits en temps réel depuis un ERP, de passer commande depuis Salesforce B2B Commerce et de synchroniser automatiquement les stocks avec l'ERP via MuleSoft.

L'objectif du projet est de démontrer la mise en œuvre d'une intégration de bout en bout entre Salesforce, MuleSoft et un ERP, en utilisant des technologies couramment rencontrées dans des environnements d'entreprise.

---

# Objectifs du projet

* Consulter les stocks ERP directement depuis Salesforce
* Synchroniser les disponibilités produits en temps réel
* Simuler un portail B2B pour des distributeurs professionnels
* Automatiser la création de commandes ERP
* Décrémenter automatiquement les stocks après validation d'une commande
* Démontrer une architecture d'intégration Salesforce ↔ MuleSoft ↔ ERP

---

# Architecture

```text
Acheteur B2B
       │
       ▼
Salesforce B2B Commerce
       │
       ▼
LWC Product Availability Hub
       │
       ▼
Flow Salesforce
       │
       ▼
Invocable Apex
       │
       ▼
Queueable Apex
       │
       ▼
REST API
       │
       ▼
MuleSoft
       │
       ▼
ERP Dolibarr
       │
       ├── Consultation des stocks
       ├── Création des commandes
       └── Mise à jour des quantités disponibles
```

---

# Fonctionnalités

## Consultation des stocks ERP

Le composant Lightning Web Component interroge MuleSoft afin de récupérer les disponibilités produits directement depuis l'ERP.

Informations affichées :

* Référence produit
* Nom produit
* Description
* Prix
* Quantité disponible
* Entrepôt
* Statut de disponibilité
* Date de dernière synchronisation ERP

---

## Catalogue multi-produits

Le portail prend en charge plusieurs références :

* AUR-001 Oceanis
* AUR-002 Chronos
* AUR-003 Celestia
* AUR-004 Titan
* AUR-005 Eclipse

---

## Synchronisation temps réel

Les quantités affichées dans Salesforce proviennent directement de l'ERP.

Après chaque achat :

* le stock ERP est mis à jour
* Salesforce affiche immédiatement les nouvelles quantités disponibles

---

## Création automatique de commandes ERP

Lorsqu'une commande est validée dans Salesforce B2B Commerce :

1. L'Order Salesforce passe au statut Activated
2. Un Flow Salesforce est déclenché
3. Le Flow exécute une action Apex Invocable
4. Une Queueable Apex effectue le callout
5. MuleSoft reçoit la demande
6. Une commande ERP est créée automatiquement

---

## Décrémentation automatique du stock

Après la création de la commande ERP :

* un mouvement de stock est créé dans Dolibarr
* les quantités sont décrémentées dans l'entrepôt concerné
* les nouvelles quantités sont immédiatement visibles dans Salesforce

---

# Technologies utilisées

## Salesforce

* Salesforce B2B Commerce
* Lightning Web Components (LWC)
* Apex
* Queueable Apex
* Invocable Apex
* Flow Builder
* Named Credentials
* Experience Cloud

## Intégration

* MuleSoft
* REST API
* JSON

## ERP

* Dolibarr ERP

---

# Composants Salesforce

## LWC

### AurelianAvailabilityHub

Fonctionnalités :

* Affichage du catalogue
* Consultation du stock
* Affichage des images produits
* Gestion du panier
* Rafraîchissement temps réel

---

## Apex

### AurelianAvailabilityController

Responsable de :

* récupérer les informations du Buyer
* appeler le service d'intégration

### AurelianAvailabilityService

Responsable de :

* effectuer les callouts REST
* communiquer avec MuleSoft

### AurelianOrderSyncJob

Responsable de :

* synchroniser les commandes Salesforce vers l'ERP

### AurelianOrderSyncInvoker

Responsable de :

* exposer l'action Apex au Flow Salesforce

---

# MuleSoft

Deux endpoints principaux sont exposés :

## GET /product-availability

Retourne :

* stock
* prix
* description
* disponibilité

directement depuis Dolibarr.

## POST /stock-reservations

Permet :

* la création d'une commande ERP
* la décrémentation du stock
* la confirmation de réservation

---

# Cas d'utilisation

## Consultation

L'utilisateur consulte le catalogue et visualise les disponibilités en temps réel.

## Achat

L'utilisateur ajoute un produit au panier et valide sa commande.

## Synchronisation

La commande est automatiquement transmise à l'ERP via MuleSoft.

## Mise à jour du stock

Le stock est décrémenté dans l'ERP puis reflété dans Salesforce.

---

# Résultats obtenus

✔ Consultation des stocks ERP en temps réel

✔ Synchronisation Salesforce ↔ MuleSoft ↔ ERP

✔ Création automatique de commandes ERP

✔ Décrémentation automatique des stocks

✔ Mise à jour instantanée du portail B2B

✔ Architecture orientée intégration

---

# Compétences démontrées

* Salesforce B2B Commerce
* Développement Lightning Web Components
* Développement Apex
* Flows Salesforce
* Intégration REST
* MuleSoft
* Architecture d'intégration
* Synchronisation ERP
* Gestion des stocks
* Automatisation des processus métiers

---

# Auteur

Karim Tayassi

Salesforce Developer | Platform Developer I Certified | Integration & B2B Commerce Enthusiast


