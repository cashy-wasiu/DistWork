;; title: DistWork
;; version: 1.0.0
;; summary: Synthetic index for distributed work infrastructure
;; description: A smart contract managing a synthetic index for distributed work infrastructure,
;;              collaboration tools, and remote workforce technologies. Tracks components, weights,
;;              and valuations with governance capabilities.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-weight (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-index-paused (err u106))

;; Maximum number of components in the index
(define-constant max-components u50)

;; data vars
;;
(define-data-var index-name (string-ascii 50) "DistWork Index")
(define-data-var index-symbol (string-ascii 10) "DWORK")
(define-data-var total-components uint u0)
(define-data-var index-paused bool false)
(define-data-var last-rebalance-block uint block-height)

;; data maps
;;

;; Map to store component information
;; Each component represents a distributed work technology or platform
(define-map components
  { component-id: uint }
  {
    name: (string-ascii 50),
    symbol: (string-ascii 10),
    weight: uint,  ;; Weight in basis points (1% = 100, 100% = 10000)
    price: uint,   ;; Price in micro-STX
    active: bool
  }
)

;; Map to track component IDs by symbol for easy lookup
(define-map component-symbol-to-id
  { symbol: (string-ascii 10) }
  { component-id: uint }
)

;; Map to store index value history
(define-map index-values
  { block-height: uint }
  { total-value: uint }
)

;; Map for authorized managers who can update prices
(define-map authorized-managers
  { manager: principal }
  { authorized: bool }
)

;; private functions
;;

;; public functions
;;

;; Add a new component to the index
(define-public (add-component (name (string-ascii 50)) (symbol (string-ascii 10)) (weight uint) (price uint))
  (let
    (
      (current-total (var-get total-components))
      (new-component-id (+ current-total u1))
    )
    ;; Check permissions
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Check if component already exists
    (asserts! (is-none (map-get? component-symbol-to-id { symbol: symbol })) err-already-exists)
    ;; Validate weight (must be between 0 and 10000 basis points)
    (asserts! (<= weight u10000) err-invalid-weight)
    ;; Validate price
    (asserts! (> price u0) err-invalid-price)
    ;; Check max components limit
    (asserts! (< current-total max-components) (err u107))

    ;; Store component data
    (map-set components
      { component-id: new-component-id }
      {
        name: name,
        symbol: symbol,
        weight: weight,
        price: price,
        active: true
      }
    )

    ;; Map symbol to ID
    (map-set component-symbol-to-id
      { symbol: symbol }
      { component-id: new-component-id }
    )

    ;; Update total components count
    (var-set total-components new-component-id)

    (ok new-component-id)
  )
)

;; Update component weight (for rebalancing)
(define-public (update-component-weight (component-id uint) (new-weight uint))
  (let
    (
      (component (unwrap! (map-get? components { component-id: component-id }) err-not-found))
    )
    ;; Check permissions
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Validate weight
    (asserts! (<= new-weight u10000) err-invalid-weight)

    ;; Update component weight
    (map-set components
      { component-id: component-id }
      (merge component { weight: new-weight })
    )

    (ok true)
  )
)

;; Update component price
(define-public (update-component-price (component-id uint) (new-price uint))
  (let
    (
      (component (unwrap! (map-get? components { component-id: component-id }) err-not-found))
      (is-manager (default-to false (get authorized (map-get? authorized-managers { manager: tx-sender }))))
    )
    ;; Check if caller is authorized (owner or authorized manager)
    (asserts! (or (is-eq tx-sender contract-owner) is-manager) err-unauthorized)
    ;; Check if index is not paused
    (asserts! (not (var-get index-paused)) err-index-paused)
    ;; Validate price
    (asserts! (> new-price u0) err-invalid-price)

    ;; Update component price
    (map-set components
      { component-id: component-id }
      (merge component { price: new-price })
    )

    (ok true)
  )
)

;; Toggle component active status
(define-public (toggle-component-status (component-id uint))
  (let
    (
      (component (unwrap! (map-get? components { component-id: component-id }) err-not-found))
      (current-status (get active component))
    )
    ;; Check permissions
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    ;; Toggle active status
    (map-set components
      { component-id: component-id }
      (merge component { active: (not current-status) })
    )

    (ok (not current-status))
  )
)

;; Record index value at current block
(define-public (record-index-value)
  (let
    (
      (total-value (fold sum-component-value
        (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
              u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
              u41 u42 u43 u44 u45 u46 u47 u48 u49 u50)
        u0))
      (is-manager (default-to false (get authorized (map-get? authorized-managers { manager: tx-sender }))))
    )
    ;; Check if caller is authorized
    (asserts! (or (is-eq tx-sender contract-owner) is-manager) err-unauthorized)

    ;; Store the index value
    (map-set index-values
      { block-height: block-height }
      { total-value: total-value }
    )

    (ok total-value)
  )
)

;; Authorize a manager to update prices
(define-public (authorize-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-managers
      { manager: manager }
      { authorized: true }
    )
    (ok true)
  )
)

;; Revoke manager authorization
(define-public (revoke-manager (manager principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-managers
      { manager: manager }
      { authorized: false }
    )
    (ok true)
  )
)

;; Pause/unpause the index
(define-public (set-index-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set index-paused paused)
    (ok true)
  )
)

;; Trigger rebalance event
(define-public (trigger-rebalance)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set last-rebalance-block block-height)
    (ok true)
  )
)

;; read only functions
;;

;; Get component details by ID
(define-read-only (get-component (component-id uint))
  (ok (map-get? components { component-id: component-id }))
)

;; Get component ID by symbol
(define-read-only (get-component-id-by-symbol (symbol (string-ascii 10)))
  (ok (map-get? component-symbol-to-id { symbol: symbol }))
)

;; Get total number of components
(define-read-only (get-total-components)
  (ok (var-get total-components))
)

;; Get index name
(define-read-only (get-index-name)
  (ok (var-get index-name))
)

;; Get index symbol
(define-read-only (get-index-symbol)
  (ok (var-get index-symbol))
)

;; Check if index is paused
(define-read-only (get-index-paused)
  (ok (var-get index-paused))
)

;; Get last rebalance block
(define-read-only (get-last-rebalance-block)
  (ok (var-get last-rebalance-block))
)

;; Get index value at specific block
(define-read-only (get-index-value-at-block (block uint))
  (ok (map-get? index-values { block-height: block }))
)

;; Check if a principal is an authorized manager
(define-read-only (is-authorized-manager (manager principal))
  (default-to false (get authorized (map-get? authorized-managers { manager: manager })))
)

;; Get the most recently recorded index value
;; Note: This returns the last recorded value. To get the current calculated value,
;; call record-index-value (which requires authorization) or check a specific block height.
(define-read-only (calculate-index-value)
  (ok (get-index-value-at-block block-height))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Get the current calculated index value
;; This is calculated on-the-fly based on current component prices and weights
;; Note: External callers should use record-index-value to update and get the value,
;; or use get-index-value-at-block to retrieve a previously recorded value
(define-read-only (get-index-value)
  (ok (fold sum-component-value
    (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
          u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
          u41 u42 u43 u44 u45 u46 u47 u48 u49 u50)
    u0))
)

;; Read-only helper function for fold to calculate component value
;; This is used by get-index-value to sum up all component values
(define-read-only (sum-component-value (component-id uint) (accumulated-value uint))
  (match (map-get? components { component-id: component-id })
    component
    (if (get active component)
      (+ accumulated-value (/ (* (get price component) (get weight component)) u10000))
      accumulated-value
    )
    accumulated-value
  )
)
