;; title: plant-vs-human-thirst-confusion-resolver
;; version: 1.0.0
;; summary: Ensures humans get watered as much as their plants
;; description: Tracks and resolves confusion between plant and human hydration needs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-invalid-name (err u204))
(define-constant err-confusion-detected (err u205))
(define-constant err-no-plants (err u206))
(define-constant err-no-humans (err u207))

(define-constant max-plant-name-length u50)
(define-constant min-water-amount u10)
(define-constant max-water-amount u5000)
(define-constant confusion-threshold u3) ;; Plants watered 3x more than humans

;; Data Variables
(define-data-var total-humans uint u0)
(define-data-var total-plants uint u0)
(define-data-var global-confusion-count uint u0)

;; Data Maps
(define-map human-registry
  principal
  {
    total-water-consumed: uint,
    watering-count: uint,
    last-watered-block: uint,
    registration-block: uint,
    needs-reminder: bool,
    active: bool
  }
)

(define-map plant-registry
  { owner: principal, plant-name: (string-ascii 50) }
  {
    total-water-received: uint,
    watering-count: uint,
    last-watered-block: uint,
    registration-block: uint,
    plant-type: (string-ascii 30),
    active: bool
  }
)

(define-map human-plant-count
  principal
  uint
)

(define-map watering-events
  { owner: principal, event-id: uint }
  {
    target-type: (string-ascii 10),
    target-name: (string-ascii 50),
    amount: uint,
    block-height: uint
  }
)

(define-map event-counter
  principal
  uint
)

(define-map confusion-log
  { owner: principal, confusion-id: uint }
  {
    human-count: uint,
    plant-count: uint,
    ratio: uint,
    detected-block: uint,
    resolved: bool
  }
)

(define-map confusion-counter
  principal
  uint
)

(define-map comparative-stats
  { owner: principal, period: uint }
  {
    human-water: uint,
    plant-water: uint,
    balance-score: uint
  }
)

;; Private Functions

(define-private (calculate-ratio (plant-count uint) (human-count uint))
  (if (is-eq human-count u0)
    u999
    (/ (* plant-count u100) human-count)
  )
)

(define-private (calculate-balance-score (human-water uint) (plant-water uint))
  (let
    (
      (total (+ human-water plant-water))
      (ideal-human (/ (* total u60) u100))
      (difference (if (>= human-water ideal-human)
                    (- human-water ideal-human)
                    (- ideal-human human-water)))
    )
    (if (is-eq total u0)
      u100
      (- u100 (/ (* difference u100) total))
    )
  )
)

(define-private (check-confusion-threshold (owner principal))
  (let
    (
      (human-data (unwrap! (map-get? human-registry owner) false))
      (plant-count (default-to u0 (map-get? human-plant-count owner)))
    )
    (if (is-eq plant-count u0)
      false
      (let
        (
          (ratio (calculate-ratio plant-count (get watering-count human-data)))
        )
        (>= ratio (* confusion-threshold u100))
      )
    )
  )
)

(define-private (get-current-period)
  (/ stacks-block-height u1008) ;; Approximately 7 days
)

;; Public Functions

(define-public (register-human)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? human-registry caller)) err-already-exists)
    
    (map-set human-registry caller {
      total-water-consumed: u0,
      watering-count: u0,
      last-watered-block: u0,
      registration-block: stacks-block-height,
      needs-reminder: false,
      active: true
    })
    
    (map-set human-plant-count caller u0)
    (map-set event-counter caller u0)
    (map-set confusion-counter caller u0)
    (var-set total-humans (+ (var-get total-humans) u1))
    
    (ok true)
  )
)

(define-public (register-plant (plant-name (string-ascii 50)) (plant-type (string-ascii 30)))
  (let
    (
      (caller tx-sender)
      (human-data (unwrap! (map-get? human-registry caller) err-no-humans))
    )
    (asserts! (> (len plant-name) u0) err-invalid-name)
    (asserts! (<= (len plant-name) max-plant-name-length) err-invalid-name)
    (asserts! (is-none (map-get? plant-registry { owner: caller, plant-name: plant-name })) err-already-exists)
    
    (map-set plant-registry
      { owner: caller, plant-name: plant-name }
      {
        total-water-received: u0,
        watering-count: u0,
        last-watered-block: u0,
        registration-block: stacks-block-height,
        plant-type: plant-type,
        active: true
      }
    )
    
    (map-set human-plant-count caller (+ (default-to u0 (map-get? human-plant-count caller)) u1))
    (var-set total-plants (+ (var-get total-plants) u1))
    
    (ok true)
  )
)

(define-public (water-human (amount uint))
  (let
    (
      (caller tx-sender)
      (human-data (unwrap! (map-get? human-registry caller) err-not-found))
      (event-id (default-to u0 (map-get? event-counter caller)))
      (current-period (get-current-period))
    )
    (asserts! (>= amount min-water-amount) err-invalid-amount)
    (asserts! (<= amount max-water-amount) err-invalid-amount)
    
    ;; Log watering event
    (map-set watering-events
      { owner: caller, event-id: event-id }
      {
        target-type: "human",
        target-name: "self",
        amount: amount,
        block-height: stacks-block-height
      }
    )
    
    ;; Update human registry
    (map-set human-registry caller (merge human-data {
      total-water-consumed: (+ (get total-water-consumed human-data) amount),
      watering-count: (+ (get watering-count human-data) u1),
      last-watered-block: stacks-block-height,
      needs-reminder: false
    }))
    
    ;; Update comparative stats
    (let
      (
        (stats (default-to
          { human-water: u0, plant-water: u0, balance-score: u100 }
          (map-get? comparative-stats { owner: caller, period: current-period })
        ))
      )
      (map-set comparative-stats
        { owner: caller, period: current-period }
        {
          human-water: (+ (get human-water stats) amount),
          plant-water: (get plant-water stats),
          balance-score: (calculate-balance-score
            (+ (get human-water stats) amount)
            (get plant-water stats)
          )
        }
      )
    )
    
    (map-set event-counter caller (+ event-id u1))
    (ok event-id)
  )
)

(define-public (water-plant (plant-name (string-ascii 50)) (amount uint))
  (let
    (
      (caller tx-sender)
      (plant-data (unwrap! (map-get? plant-registry { owner: caller, plant-name: plant-name }) err-not-found))
      (human-data (unwrap! (map-get? human-registry caller) err-no-humans))
      (event-id (default-to u0 (map-get? event-counter caller)))
      (current-period (get-current-period))
    )
    (asserts! (>= amount min-water-amount) err-invalid-amount)
    (asserts! (<= amount max-water-amount) err-invalid-amount)
    
    ;; Log watering event
    (map-set watering-events
      { owner: caller, event-id: event-id }
      {
        target-type: "plant",
        target-name: plant-name,
        amount: amount,
        block-height: stacks-block-height
      }
    )
    
    ;; Update plant registry
    (map-set plant-registry
      { owner: caller, plant-name: plant-name }
      (merge plant-data {
        total-water-received: (+ (get total-water-received plant-data) amount),
        watering-count: (+ (get watering-count plant-data) u1),
        last-watered-block: stacks-block-height
      })
    )
    
    ;; Update comparative stats
    (let
      (
        (stats (default-to
          { human-water: u0, plant-water: u0, balance-score: u100 }
          (map-get? comparative-stats { owner: caller, period: current-period })
        ))
      )
      (map-set comparative-stats
        { owner: caller, period: current-period }
        {
          human-water: (get human-water stats),
          plant-water: (+ (get plant-water stats) amount),
          balance-score: (calculate-balance-score
            (get human-water stats)
            (+ (get plant-water stats) amount)
          )
        }
      )
    )
    
    ;; Check for confusion
    (if (check-confusion-threshold caller)
      (begin
        (map-set human-registry caller (merge human-data { needs-reminder: true }))
        (var-set global-confusion-count (+ (var-get global-confusion-count) u1))
        (ok event-id)
      )
      (ok event-id)
    )
  )
)

(define-public (resolve-confusion)
  (let
    (
      (caller tx-sender)
      (human-data (unwrap! (map-get? human-registry caller) err-not-found))
      (confusion-id (default-to u0 (map-get? confusion-counter caller)))
      (plant-count (default-to u0 (map-get? human-plant-count caller)))
    )
    (asserts! (get needs-reminder human-data) err-confusion-detected)
    
    (map-set confusion-log
      { owner: caller, confusion-id: confusion-id }
      {
        human-count: (get watering-count human-data),
        plant-count: plant-count,
        ratio: (calculate-ratio plant-count (get watering-count human-data)),
        detected-block: stacks-block-height,
        resolved: true
      }
    )
    
    (map-set human-registry caller (merge human-data { needs-reminder: false }))
    (map-set confusion-counter caller (+ confusion-id u1))
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-human-status (user principal))
  (ok (unwrap! (map-get? human-registry user) err-not-found))
)

(define-read-only (get-plant-status (owner principal) (plant-name (string-ascii 50)))
  (ok (unwrap! (map-get? plant-registry { owner: owner, plant-name: plant-name }) err-not-found))
)

(define-read-only (check-confusion-status (user principal))
  (let
    (
      (human-data (unwrap! (map-get? human-registry user) err-not-found))
      (plant-count (default-to u0 (map-get? human-plant-count user)))
    )
    (ok {
      needs-reminder: (get needs-reminder human-data),
      human-watering-count: (get watering-count human-data),
      plant-count: plant-count,
      confusion-detected: (check-confusion-threshold user)
    })
  )
)

(define-read-only (get-comparative-report (owner principal) (period uint))
  (ok (unwrap!
    (map-get? comparative-stats { owner: owner, period: period })
    err-not-found
  ))
)

(define-read-only (get-watering-event (owner principal) (event-id uint))
  (ok (unwrap! (map-get? watering-events { owner: owner, event-id: event-id }) err-not-found))
)

(define-read-only (get-confusion-entry (owner principal) (confusion-id uint))
  (ok (unwrap! (map-get? confusion-log { owner: owner, confusion-id: confusion-id }) err-not-found))
)

(define-read-only (get-plant-count (owner principal))
  (ok (default-to u0 (map-get? human-plant-count owner)))
)

(define-read-only (get-event-count (owner principal))
  (ok (default-to u0 (map-get? event-counter owner)))
)

(define-read-only (get-global-stats)
  (ok {
    total-humans: (var-get total-humans),
    total-plants: (var-get total-plants),
    confusion-count: (var-get global-confusion-count)
  })
)

(define-read-only (get-current-period-stats (owner principal))
  (let
    (
      (current-period (get-current-period))
    )
    (match (map-get? comparative-stats { owner: owner, period: current-period })
      stats (ok stats)
      (ok { human-water: u0, plant-water: u0, balance-score: u100 })
    )
  )
)

