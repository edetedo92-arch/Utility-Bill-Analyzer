;; Bill Parser Contract
;; Upload, parse, and manage utility bills on-chain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-period (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-invalid-usage (err u106))

;; Data Variables
(define-data-var bill-counter uint u0)
(define-data-var total-bills uint u0)
(define-data-var total-amount-processed uint u0)

;; Data Maps
(define-map bills
  { bill-id: uint }
  {
    user: principal,
    period: uint,
    amount: uint,
    usage: uint,
    utility-type: (string-ascii 20),
    paid: bool,
    timestamp: uint,
    notes: (string-utf8 256)
  }
)

(define-map user-bills
  { user: principal, index: uint }
  { bill-id: uint }
)

(define-map user-bill-count
  { user: principal }
  { count: uint }
)

(define-map bill-payments
  { bill-id: uint }
  {
    paid-amount: uint,
    payment-date: uint,
    payment-method: (string-ascii 20)
  }
)

;; Private Functions
(define-private (is-valid-period (period uint))
  (and (>= period u202001) (<= period u209912))
)

(define-private (is-valid-amount (amount uint))
  (and (> amount u0) (<= amount u100000000))
)

(define-private (is-valid-usage (usage uint))
  (and (>= usage u0) (<= usage u1000000))
)

;; Read-Only Functions
(define-read-only (get-bill (bill-id uint))
  (ok (map-get? bills { bill-id: bill-id }))
)

(define-read-only (get-user-bill-count (user principal))
  (default-to 
    { count: u0 }
    (map-get? user-bill-count { user: user })
  )
)

(define-read-only (get-user-bill-by-index (user principal) (index uint))
  (match (map-get? user-bills { user: user, index: index })
    bill-ref (map-get? bills { bill-id: (get bill-id bill-ref) })
    none
  )
)

(define-read-only (get-bill-payment (bill-id uint))
  (ok (map-get? bill-payments { bill-id: bill-id }))
)

(define-read-only (get-contract-stats)
  (ok {
    total-bills: (var-get total-bills),
    total-amount-processed: (var-get total-amount-processed),
    current-counter: (var-get bill-counter)
  })
)

(define-read-only (is-bill-paid (bill-id uint))
  (match (map-get? bills { bill-id: bill-id })
    bill (ok (get paid bill))
    (err err-not-found)
  )
)

(define-read-only (get-user-total-spending (user principal))
  (ok (fold calculate-user-spending (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9) u0))
)

(define-private (calculate-user-spending (index uint) (total uint))
  total
)

;; Public Functions
(define-public (upload-bill 
  (period uint)
  (amount uint)
  (usage uint)
  (utility-type (string-ascii 20))
  (notes (string-utf8 256))
)
  (let
    (
      (new-bill-id (+ (var-get bill-counter) u1))
      (user-count (get count (get-user-bill-count tx-sender)))
    )
    (asserts! (is-valid-period period) err-invalid-period)
    (asserts! (is-valid-amount amount) err-invalid-amount)
    (asserts! (is-valid-usage usage) err-invalid-usage)
    
    (map-set bills
      { bill-id: new-bill-id }
      {
        user: tx-sender,
        period: period,
        amount: amount,
        usage: usage,
        utility-type: utility-type,
        paid: false,
        timestamp: stacks-block-height,
        notes: notes
      }
    )
    
    (map-set user-bills
      { user: tx-sender, index: user-count }
      { bill-id: new-bill-id }
    )
    
    (map-set user-bill-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (var-set bill-counter new-bill-id)
    (var-set total-bills (+ (var-get total-bills) u1))
    (var-set total-amount-processed (+ (var-get total-amount-processed) amount))
    
    (ok new-bill-id)
  )
)

(define-public (mark-bill-paid 
  (bill-id uint)
  (payment-method (string-ascii 20))
)
  (let
    (
      (bill (unwrap! (map-get? bills { bill-id: bill-id }) err-not-found))
    )
    (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
    (asserts! (not (get paid bill)) err-already-exists)
    
    (map-set bills
      { bill-id: bill-id }
      (merge bill { paid: true })
    )
    
    (map-set bill-payments
      { bill-id: bill-id }
      {
        paid-amount: (get amount bill),
        payment-date: stacks-block-height,
        payment-method: payment-method
      }
    )
    
    (ok true)
  )
)

(define-public (update-bill-notes
  (bill-id uint)
  (new-notes (string-utf8 256))
)
  (let
    (
      (bill (unwrap! (map-get? bills { bill-id: bill-id }) err-not-found))
    )
    (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
    
    (map-set bills
      { bill-id: bill-id }
      (merge bill { notes: new-notes })
    )
    
    (ok true)
  )
)

(define-public (delete-bill (bill-id uint))
  (let
    (
      (bill (unwrap! (map-get? bills { bill-id: bill-id }) err-not-found))
    )
    (asserts! (is-eq (get user bill) tx-sender) err-unauthorized)
    
    (map-delete bills { bill-id: bill-id })
    (map-delete bill-payments { bill-id: bill-id })
    
    (ok true)
  )
)

