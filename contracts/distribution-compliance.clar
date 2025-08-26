;; Distribution Compliance Contract
;; Manages distribution chain and regulatory compliance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-NOT-FOUND (err u502))
(define-constant ERR-EXPIRED-LICENSE (err u503))
(define-constant ERR-AGE-VERIFICATION-FAILED (err u504))

;; Data Variables
(define-data-var next-distributor-id uint u1)
(define-data-var next-retailer-id uint u1)
(define-data-var next-shipment-id uint u1)
(define-data-var next-inspection-id uint u1)

;; Data Maps
(define-map distributors
  { distributor-id: uint }
  {
    name: (string-ascii 50),
    license-number: (string-ascii 30),
    license-expiry: uint,
    region: (string-ascii 30),
    verified: bool,
    compliance-score: uint,
    registered-by: principal,
    created-at: uint
  }
)

(define-map retailers
  { retailer-id: uint }
  {
    name: (string-ascii 50),
    license-number: (string-ascii 30),
    license-expiry: uint,
    location: (string-ascii 50),
    age-verification-system: bool,
    verified: bool,
    compliance-score: uint,
    registered-by: principal,
    created-at: uint
  }
)

(define-map shipments
  { shipment-id: uint }
  {
    product-id: uint,
    distributor-id: uint,
    retailer-id: uint,
    quantity: uint,
    alcohol-content: uint,
    beverage-type: uint,
    tracking-number: (string-ascii 30),
    requires-age-verification: bool,
    shipped-date: uint,
    delivered-date: (optional uint),
    status: (string-ascii 20),
    created-by: principal
  }
)

(define-map compliance-inspections
  { inspection-id: uint }
  {
    entity-type: (string-ascii 20),
    entity-id: uint,
    inspection-date: uint,
    inspector: principal,
    violations: (list 10 (string-ascii 50)),
    compliance-score: uint,
    passed: bool,
    notes: (string-ascii 300)
  }
)

(define-map inventory-records
  { retailer-id: uint, product-id: uint }
  {
    current-stock: uint,
    last-updated: uint,
    min-age-requirement: uint,
    updated-by: principal
  }
)

(define-map authorized-inspectors principal bool)

;; Authorization Functions
(define-private (is-inspector (user principal))
  (or (is-eq user CONTRACT-OWNER)
      (default-to false (map-get? authorized-inspectors user))))

(define-public (add-inspector (user principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-inspectors user true))))

;; Distributor Management
(define-public (register-distributor (name (string-ascii 50)) (license-number (string-ascii 30)) (license-expiry uint) (region (string-ascii 30)))
  (let ((distributor-id (var-get next-distributor-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len license-number) u0) ERR-INVALID-INPUT)
    (asserts! (> license-expiry block-height) ERR-INVALID-INPUT)
    (map-set distributors
      { distributor-id: distributor-id }
      {
        name: name,
        license-number: license-number,
        license-expiry: license-expiry,
        region: region,
        verified: false,
        compliance-score: u0,
        registered-by: tx-sender,
        created-at: block-height
      })
    (var-set next-distributor-id (+ distributor-id u1))
    (ok distributor-id)))

(define-public (verify-distributor (distributor-id uint) (compliance-score uint))
  (let ((distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) ERR-NOT-FOUND)))
    (asserts! (is-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= compliance-score u100) ERR-INVALID-INPUT)
    (asserts! (> (get license-expiry distributor) block-height) ERR-EXPIRED-LICENSE)
    (map-set distributors
      { distributor-id: distributor-id }
      (merge distributor { verified: true, compliance-score: compliance-score }))
    (ok true)))

;; Retailer Management
(define-public (register-retailer (name (string-ascii 50)) (license-number (string-ascii 30)) (license-expiry uint) (location (string-ascii 50)) (age-verification-system bool))
  (let ((retailer-id (var-get next-retailer-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len license-number) u0) ERR-INVALID-INPUT)
    (asserts! (> license-expiry block-height) ERR-INVALID-INPUT)
    (map-set retailers
      { retailer-id: retailer-id }
      {
        name: name,
        license-number: license-number,
        license-expiry: license-expiry,
        location: location,
        age-verification-system: age-verification-system,
        verified: false,
        compliance-score: u0,
        registered-by: tx-sender,
        created-at: block-height
      })
    (var-set next-retailer-id (+ retailer-id u1))
    (ok retailer-id)))

;; Shipment Management
(define-public (create-shipment (product-id uint) (distributor-id uint) (retailer-id uint) (quantity uint) (alcohol-content uint) (beverage-type uint) (tracking-number (string-ascii 30)) (requires-age-verification bool))
  (let ((shipment-id (var-get next-shipment-id))
        (distributor (unwrap! (map-get? distributors { distributor-id: distributor-id }) ERR-NOT-FOUND))
        (retailer (unwrap! (map-get? retailers { retailer-id: retailer-id }) ERR-NOT-FOUND)))
    (asserts! (get verified distributor) ERR-NOT-AUTHORIZED)
    (asserts! (get verified retailer) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)
    (asserts! (or (not requires-age-verification) (get age-verification-system retailer)) ERR-AGE-VERIFICATION-FAILED)
    (map-set shipments
      { shipment-id: shipment-id }
      {
        product-id: product-id,
        distributor-id: distributor-id,
        retailer-id: retailer-id,
        quantity: quantity,
        alcohol-content: alcohol-content,
        beverage-type: beverage-type,
        tracking-number: tracking-number,
        requires-age-verification: requires-age-verification,
        shipped-date: block-height,
        delivered-date: none,
        status: "shipped",
        created-by: tx-sender
      })
    (var-set next-shipment-id (+ shipment-id u1))
    (ok shipment-id)))

(define-public (update-shipment-status (shipment-id uint) (status (string-ascii 20)))
  (let ((shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) ERR-NOT-FOUND)))
    (asserts! (> (len status) u0) ERR-INVALID-INPUT)
    (let ((delivered-date (if (is-eq status "delivered") (some block-height) (get delivered-date shipment))))
      (map-set shipments
        { shipment-id: shipment-id }
        (merge shipment { status: status, delivered-date: delivered-date }))
      (ok true))))

;; Compliance Inspections
(define-public (conduct-inspection (entity-type (string-ascii 20)) (entity-id uint) (violations (list 10 (string-ascii 50))) (compliance-score uint) (notes (string-ascii 300)))
  (let ((inspection-id (var-get next-inspection-id)))
    (asserts! (is-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= compliance-score u100) ERR-INVALID-INPUT)
    (map-set compliance-inspections
      { inspection-id: inspection-id }
      {
        entity-type: entity-type,
        entity-id: entity-id,
        inspection-date: block-height,
        inspector: tx-sender,
        violations: violations,
        compliance-score: compliance-score,
        passed: (>= compliance-score u70),
        notes: notes
      })
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)))

;; Inventory Management
(define-public (update-inventory (retailer-id uint) (product-id uint) (current-stock uint) (min-age-requirement uint))
  (let ((retailer (unwrap! (map-get? retailers { retailer-id: retailer-id }) ERR-NOT-FOUND)))
    (asserts! (get verified retailer) ERR-NOT-AUTHORIZED)
    (map-set inventory-records
      { retailer-id: retailer-id, product-id: product-id }
      {
        current-stock: current-stock,
        last-updated: block-height,
        min-age-requirement: min-age-requirement,
        updated-by: tx-sender
      })
    (ok true)))

;; Read-only Functions
(define-read-only (get-distributor (distributor-id uint))
  (map-get? distributors { distributor-id: distributor-id }))

(define-read-only (get-retailer (retailer-id uint))
  (map-get? retailers { retailer-id: retailer-id }))

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id }))

(define-read-only (get-inspection (inspection-id uint))
  (map-get? compliance-inspections { inspection-id: inspection-id }))

(define-read-only (get-inventory (retailer-id uint) (product-id uint))
  (map-get? inventory-records { retailer-id: retailer-id, product-id: product-id }))

(define-read-only (verify-age-compliance (retailer-id uint) (min-age uint))
  (match (map-get? retailers { retailer-id: retailer-id })
    retailer (and (get verified retailer) (get age-verification-system retailer) (>= min-age u21))
    false))
