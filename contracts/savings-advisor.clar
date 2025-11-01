;; Savings Advisor Contract
;; Compare usage to averages and provide cost-saving recommendations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-already-exists (err u204))

;; Average usage constants (per month)
(define-constant avg-electricity-usage u900) ;; kWh
(define-constant avg-gas-usage u500) ;; therms
(define-constant avg-water-usage u7000) ;; gallons

;; Recommendation thresholds
(define-constant high-usage-threshold u120) ;; 120% of average
(define-constant low-usage-threshold u80) ;; 80% of average

;; Data Variables
(define-data-var recommendation-counter uint u0)
(define-data-var total-estimated-savings uint u0)
(define-data-var total-recommendations uint u0)

;; Data Maps
(define-map user-recommendations
  { user: principal, rec-id: uint }
  {
    recommendation-type: (string-ascii 50),
    estimated-monthly-savings: uint,
    implementation-cost: uint,
    payback-period: uint,
    priority: (string-ascii 10),
    description: (string-utf8 500),
    created-at: uint,
    status: (string-ascii 20)
  }
)

(define-map user-recommendation-count
  { user: principal }
  { count: uint }
)

(define-map user-usage-history
  { user: principal, period: uint }
  {
    electricity: uint,
    gas: uint,
    water: uint,
    total-cost: uint
  }
)

(define-map user-savings-tracking
  { user: principal }
  {
    total-saved: uint,
    recommendations-implemented: uint,
    average-monthly-savings: uint,
    last-updated: uint
  }
)

(define-map efficiency-upgrades
  { upgrade-type: (string-ascii 50) }
  {
    avg-cost: uint,
    avg-monthly-savings: uint,
    typical-payback: uint,
    description: (string-utf8 300)
  }
)

;; Private Functions
(define-private (calculate-percentage (value uint) (base uint))
  (if (is-eq base u0)
    u0
    (/ (* value u100) base)
  )
)

(define-private (is-high-usage (usage uint) (average uint))
  (> (calculate-percentage usage average) high-usage-threshold)
)

(define-private (is-low-usage (usage uint) (average uint))
  (< (calculate-percentage usage average) low-usage-threshold)
)

(define-private (calculate-payback-period (cost uint) (monthly-savings uint))
  (if (is-eq monthly-savings u0)
    u999
    (/ cost monthly-savings)
  )
)

;; Read-Only Functions
(define-read-only (get-recommendation (user principal) (rec-id uint))
  (ok (map-get? user-recommendations { user: user, rec-id: rec-id }))
)

(define-read-only (get-user-recommendation-count (user principal))
  (default-to
    { count: u0 }
    (map-get? user-recommendation-count { user: user })
  )
)

(define-read-only (get-user-savings (user principal))
  (ok (map-get? user-savings-tracking { user: user }))
)

(define-read-only (get-usage-comparison (user principal) (usage uint) (utility-type (string-ascii 20)))
  (let
    (
      (average (if (is-eq utility-type "electricity")
                  avg-electricity-usage
                  (if (is-eq utility-type "gas")
                    avg-gas-usage
                    avg-water-usage)))
      (percentage (calculate-percentage usage average))
    )
    (ok {
      usage: usage,
      average: average,
      percentage-of-average: percentage,
      status: (if (> percentage high-usage-threshold)
                "high"
                (if (< percentage low-usage-threshold)
                  "low"
                  "normal"))
    })
  )
)

(define-read-only (get-upgrade-info (upgrade-type (string-ascii 50)))
  (ok (map-get? efficiency-upgrades { upgrade-type: upgrade-type }))
)

(define-read-only (get-contract-stats)
  (ok {
    total-recommendations: (var-get total-recommendations),
    total-estimated-savings: (var-get total-estimated-savings),
    recommendation-counter: (var-get recommendation-counter)
  })
)

;; Public Functions
(define-public (create-recommendation
  (user principal)
  (rec-type (string-ascii 50))
  (monthly-savings uint)
  (impl-cost uint)
  (priority (string-ascii 10))
  (description (string-utf8 500))
)
  (let
    (
      (user-count (get count (get-user-recommendation-count user)))
      (payback (calculate-payback-period impl-cost monthly-savings))
    )
    (asserts! (> monthly-savings u0) err-invalid-input)
    
    (map-set user-recommendations
      { user: user, rec-id: user-count }
      {
        recommendation-type: rec-type,
        estimated-monthly-savings: monthly-savings,
        implementation-cost: impl-cost,
        payback-period: payback,
        priority: priority,
        description: description,
        created-at: stacks-block-height,
        status: "pending"
      }
    )
    
    (map-set user-recommendation-count
      { user: user }
      { count: (+ user-count u1) }
    )
    
    (var-set total-recommendations (+ (var-get total-recommendations) u1))
    (var-set total-estimated-savings (+ (var-get total-estimated-savings) monthly-savings))
    
    (ok user-count)
  )
)

(define-public (mark-recommendation-implemented
  (rec-id uint)
  (actual-savings uint)
)
  (let
    (
      (rec (unwrap! (map-get? user-recommendations { user: tx-sender, rec-id: rec-id }) err-not-found))
      (savings-data (default-to
        { total-saved: u0, recommendations-implemented: u0, average-monthly-savings: u0, last-updated: u0 }
        (map-get? user-savings-tracking { user: tx-sender })))
    )
    (asserts! (is-eq (get status rec) "pending") err-already-exists)
    
    (map-set user-recommendations
      { user: tx-sender, rec-id: rec-id }
      (merge rec { status: "implemented" })
    )
    
    (let
      (
        (new-impl-count (+ (get recommendations-implemented savings-data) u1))
        (new-total-saved (+ (get total-saved savings-data) actual-savings))
      )
      (map-set user-savings-tracking
        { user: tx-sender }
        {
          total-saved: new-total-saved,
          recommendations-implemented: new-impl-count,
          average-monthly-savings: (/ new-total-saved new-impl-count),
          last-updated: stacks-block-height
        }
      )
    )
    
    (ok true)
  )
)

(define-public (record-usage
  (period uint)
  (electricity uint)
  (gas uint)
  (water uint)
  (total-cost uint)
)
  (begin
    (map-set user-usage-history
      { user: tx-sender, period: period }
      {
        electricity: electricity,
        gas: gas,
        water: water,
        total-cost: total-cost
      }
    )
    (ok true)
  )
)

(define-public (analyze-and-recommend (usage uint) (utility-type (string-ascii 20)))
  (let
    (
      (average (if (is-eq utility-type "electricity")
                  avg-electricity-usage
                  (if (is-eq utility-type "gas")
                    avg-gas-usage
                    avg-water-usage)))
    )
    (if (is-high-usage usage average)
      (create-recommendation
        tx-sender
        "reduce-usage"
        u5000 ;; $50 estimated savings
        u0
        "high"
        u"Your usage is above average. Consider energy-efficient appliances."
      )
      (ok u0)
    )
  )
)

(define-public (add-efficiency-upgrade
  (upgrade-type (string-ascii 50))
  (avg-cost uint)
  (avg-savings uint)
  (description (string-utf8 300))
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set efficiency-upgrades
      { upgrade-type: upgrade-type }
      {
        avg-cost: avg-cost,
        avg-monthly-savings: avg-savings,
        typical-payback: (calculate-payback-period avg-cost avg-savings),
        description: description
      }
    )
    
    (ok true)
  )
)

