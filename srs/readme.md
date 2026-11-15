# Software Requirements Specifications (SRS)

## Project: Recipe and Pantry (Mobile Application)

## 1. System Overview & Architectural Baseline

**Recipe and Pantry** is an offline-first mobile application developed using **Flutter** and **Firebase**, integrated with TheMealDB REST API and native device hardware (camera and OS notification scheduler).

To guarantee uninterrupted kitchen and grocery-store usability without network dependency, the system implements a Local-First Repository Architecture:

* **Local Data Store:** SQLite (via drift or sqflite) serves as the single source of truth for the UI, ensuring zero-latency (no perceptible delay) reads and writes.

* **Cloud Data Store:** Cloud Firestore persists user-scoped collections across devices, reconciled asynchronously via Firebase Authentication. 

* **External Integrations:** **TheMealDB API** provides recipe metadata and ingredient taxonomies, while **Open Food Facts API** (supplemented by a local barcode dictionary) resolves scanned product barcodes into human-readable ingredient names.

## 2. Functional Requirements

Requirements are prioritized using the MoSCoW scale: M (Must Have), S (Should Have), and C (Could Have).

### 2.1 Authentication & User Management Session

* **FR-1.1 (M) – Guest / Offline Onboarding:** The system shall allow a user to launch and use all core offline features immediately via Firebase Anonymous Authentication without requiring an active internet connection or account registration.

* **FR-1.2 (M) – Cloud Account Registration & Login:** The system shall support user authentication via Email/Password and Google Sign-In using Firebase Auth.

* **FR-1.3 (S) – Anonymous-to-Permanent Account Linking:** The system shall allow an anonymous guest user to link their session to a permanent Email or Google account, migrating all existing local pantry and shopping list records under their permanent `userId` without data loss.

* **FR-1.4 (M) – Session Persistence & Sign-Out:** The system shall persist authentication tokens securely across app restarts and clear sensitive local user caches upon explicit sign-out after confirming all pending sync operations are complete.

### 2.2 Pantry Inventory Management (Offline-First CRUD)

* **FR-2.1 (M) – Create Pantry Item:** The system shall allow users to add a pantry item specifying `name` (required), `quantity` (default `1`), `unit` (e.g., `pcs`, `g`, `kg`, `ml`, `L`, `cups`), `storageZone` (`Fridge`, `Freezer`, `Pantry`, `Spices`), and `expiryDate` (optional).

* **FR-2.2 (M) – Standardized Ingredient Autocomplete:**  The system shall provide real-time autocomplete suggestions during item entry, seeded from a locally cached copy of TheMealDB’s ingredient directory (`list.php?i=list`), so user entries match recipe ingredient keys accurately.

* **FR-2.3 (M) – Read, Filter, and Sort Inventory:** The system shall display pantry items grouped or filtered by `storageZone` and sorted by `expiryDate` (ascending), `name` (alphabetical), or `createdAt` (most recent).

* **FR-2.4 (M) – Update & Quick-Adjust Quantity:** The system shall allow users to edit any pantry item attribute and provide single-tap `+ / -` controls to increment or decrement item quantities directly from the list view.

* **FR-2.5 (M) – Delete & Consume Item:** The system shall allow users to delete items via swipe gesture or detail view, automatically removing the item from active inventory and canceling associated expiry notifications.

### 2.3 Camera Barcode Scanning

* **FR-3.1 (M) – Real-Time Barcode Capture:** The system shall activate the device's rear camera via `mobile_scanner` to detect 1D/2D retail barcodes (`EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`) within a bounded viewfinder overlay, providing a flashlight toggle and haptic  feedback upon detection.

* **FR-3.2 (M) – Two-Tier Barcode Lookup:** Upon scanning a barcode, the system shall first query the local `barcode_cache` table; if no match exists and internet connectivity is available, the system shall query the Open Food Facts REST API (`[https://world.openfoodfacts.org/api/v2/product/](https://world.openfoodfacts.org/api/v2/product/){barcode}.json`) and cache the resolved product name locally.

* **FR-3.3 (M) – Manual Entry Fallback:** If a scanned barcode is unrecognized or the device is offline with no cached entry, the system shall pre-fill the raw barcode string and navigate smoothly to the manual item entry form so the user can name and save the product (which simultaneously saves the mapping to `barcode_cache` for future offline scans).

### 2.4 Expiry Tracking & Local Notification Engine

* **FR-4.1 (M) – Freshness State Classification:** The system shall dynamically classify each pantry item with an expiry date into one of three states:

    - Fresh: `expiryDate - currentDate > 3 days` (Green indicator)

    - Expiring Soon: `0 <= expiryDate - currentDate <= 3 days` (Amber indicator)

    - Expired: `expiryDate < currentDate` (Red indicator)

* **FR-4.2 (M) – Deterministic Local Notification Scheduling:** When a pantry item with an `expiryDate` is created or updated, the system shall schedule local OS notifications via `flutter_local_notifications` at user-configurable lead times (default: 3 days prior at 09:00 local time and 1 day prior at 09:00 local time) without requiring server connectivity.

* **FR-4.3 (M) – Notification Lifecycle Integrity:** The system shall cancel scheduled notifications immediately if an item is deleted or consumed, and reschedule them idempotently (producing the same exact state without duplicate alerts) if the item's `expiryDate` is modified.

* **FR-4.4 (S) – Deep-Link Notification Navigation:** Tapping an expiry notification shall launch the application directly to the Pantry screen filtered to Expiring Soon items.

### 2.5 Recipe Discovery & Ingredient Gap Analysis

* **FR-5.1 (M) – Pantry-Driven Recipe Matching:** The system shall query TheMealDB API (`filter.php?i={ingredient}`) using the user's top available ingredients—prioritizing items flagged as *Expiring Soon*—and fetch full meal details (`lookup.php?i={mealId}`) to compute a local Match Score (`matchedIngredients / totalRecipeIngredients * 100`).

* **FR-5.2 (M) – Keyword & Category Recipe Search:** The system shall allow users to search recipes by meal name (`search.php?s={query}`) or filter by meal category (`filter.php?c={category}`) when online.

* **FR-5.3 (M) – Ingredient Gap Analysis View:** On the Recipe Detail screen, the system shall compare the recipe's required ingredients against the user's current local pantry using case-insensitive normalized string matching, visually partitioning ingredients into Available in Pantry and Missing Ingredients.

* **FR-5.4 (M) – Mandatory Data Source Attribution:** The system shall display a clear, non-obscured attribution badge (**"Recipe data provided by TheMealDB"** with a clickable hyperlink to `[https://www.themealdb.com](https://www.themealdb.com)`) on all recipe listing headers, recipe detail screens, and the application's *About / Credits* screen.

* **FR-5.5 (S) – Offline Recipe Bookmarking:** The system shall allow users to bookmark recipes, persisting full instructions, measurements, and cached thumbnails locally so saved recipes remain readable offline.

### 2.6 Smart Shopping List

* **FR-6.1 (M) – Manual Shopping Item CRUD:** The system shall allow users to manually add, edit, check off, and delete grocery items offline. 

* **FR-6.2 (M) – One-Tap Missing Ingredient Import:** From any Recipe Detail screen, the system shall allow the user to export all Missing Ingredients to the shopping list with one tap, automatically deduplicating items already present on the list.

* **FR-6.3 (M) – Bulk Restock to Pantry:** The system shall provide a **"Move Checked Items to Pantry"** action that transfers all checked shopping list items into the active Pantry inventory (prompting optionally for expiry dates) and removes them from the shopping list.

### 2.7 Cloud Synchronization

* **FR-7.1 (M) – Offline Mutation Queue:** Every local write operation (`INSERT`, `UPDATE`, `DELETE`) on pantry or shopping list records shall mark the local row with a `syncStatus` (`PENDING_UPSERT` or `PENDING_DELETE`) and an `updatedAt` UTC timestamp.

* **FR-7.2 (M) – Automatic Background Sync:** Upon detecting network restoration (`connectivity_plus`) or app foregrounding while online, the sync engine shall push pending local mutations to Cloud Firestore and pull remote changes modified since `lastSyncTimestamp`.

* **FR-7.3 (M) – Conflict Resolution:** If a record was modified both locally while offline and remotely on another device, the system shall resolve the conflict deterministically using Last-Write-Wins (LWW) based on the UTC `updatedAt` timestamp.
 

## 3. Non-Functional Requirements

### 3.1 Performance & Responsiveness

* **NFR-1.1 – Local Storage Latency:** All offline pantry and shopping list CRUD operations (create, read, update, delete) shall complete and reflect in the UI within 100 milliseconds.

* **NFR-1.2 – Barcode Detection Speed:** The camera scanner shall decode a clearly framed, well-lit retail barcode within **1.5 seconds** of camera focus.

* **NFR-1.3 – Application Cold Start:** The application shall render the initial interactive Pantry screen within 2.5 seconds on mid-range Android (API 26+) and iOS (iOS 14+) devices without blocking on network requests.

### 3.2 Offline Reliability & Availability

* **NFR-2.1 – Core Offline Continuity:** 100% of Pantry management, Barcode scanning (for cached or manual entry), Expiry notifications, Bookmarked recipes, and Shopping List features shall remain operational with **zero network connectivity**.

* **NFR-2.2 – Crash-Safe Persistence:** Local database writes shall use atomic ACID transactions so abrupt app termination or battery loss never corrupts user inventory.

### 3.3 Security & Privacy 

* **NFR-3.1 – Tenant Data Isolation:** Cloud Firestore Security Rules shall strictly enforce user-level isolation such that authenticated users can only read or write documents under `/users/{request.auth.uid}/**`.

* **NFR-3.2 – Principle of Least Privilege Permissions:** The application shall request `CAMERA` and `POST_NOTIFICATIONS` runtime permissions contextually (only when the user initiates a scan or sets an expiry date) and degrade gracefully to manual entry if denied.

* **NFR-3.3 – Transport Security:** All communication with Firebase services, TheMealDB API, and Open Food Facts API shall occur exclusively over HTTPS (TLS 1.2+).

### 3.4 Usability & Accessability

* **NFR-4.1 – Dual-Cue Status Indicators:** Expiry status badges shall combine color coding (Green/Amber/Red) with explicit text labels (e.g., "Expires in 2d") and icons to ensure accessibility for color-blind users (WCAG 2.1 Level AA compliance).

* **NFR-4.2 – One-Handed Ergonomics:** Primary actions (Add Item, Scan Barcode, Check Off Grocery Item) shall be reachable within the lower 60% thumb zone of standard mobile viewports.

### Maintainability & API Complaince

* **NFR-5.1 – Response Caching & Rate Limiting:** TheMealDB API responses (`list.php`, `categories.php`, and repeated `lookup.php` calls) shall be cached locally with a 24-hour Time-To-Live (TTL) to minimize redundant network calls and respect fair-use API limits.

* **NFR-5.2 – Layered Architecture:** The Flutter codebase shall enforce separation of concerns across Presentation (Widgets/State Management), Domain (Entities/Use Cases), and Data (Local SQLite DAO + Remote Firestore/REST Data Sources).