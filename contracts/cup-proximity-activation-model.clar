;; title: cup-proximity-activation-model
;; version: 1.0.0
;; summary: Tracks hydration intentions vs reality with proximity correlation
;; description: Correlates drinking frequency with distance to water bottle and meme density

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-invalid-proximity (err u104))
(define-constant err-no-data (err u105))

(define-constant max-proximity u10000) ;; Maximum distance in centimeters (100m)
(define-constant min-daily-goal u500) ;; Minimum 500ml daily
(define-constant max-daily-goal u10000) ;; Maximum 10L daily

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var global-meme-density uint u0)

;; Data Maps
(define-map user-profiles
  principal
  {
    daily-goal: uint,
    total-consumed: uint,
    consumption-count: uint,
    current-proximity: uint,
    last-drink-block: uint,
    registration-block: uint,
    active: bool
  }
)

(define-map consumption-log
  { user: principal, log-id: uint }
  {
    amount: uint,
    proximity: uint,
    block-height: uint,
    meme-density: uint
  }
)

(define-map user-log-counter
  principal
  uint
)

(define-map proximity-history
  { user: principal, entry-id: uint }
  {
    distance: uint,
    block-height: uint,
    impact-score: uint
  }
)

(define-map user-proximity-counter
  principal
  uint
)

(define-map daily-stats
  { user: principal, day: uint }
  {
    consumed: uint,
    goal: uint,
    achievement-rate: uint
  }
)

;; Private Functions

(define-private (calculate-impact-score (proximity uint) (meme-density uint))
  (let
    (
      (proximity-factor (if (<= proximity u100) u100 (/ u10000 proximity)))
      (meme-factor (+ u50 (/ meme-density u2)))
    )
    (/ (* proximity-factor meme-factor) u100)
  )
)

(define-private (get-current-day)
  (/ stacks-block-height u144) ;; Approximately 144 blocks per day
)

(define-private (calculate-achievement-rate (consumed uint) (goal uint))
  (if (is-eq goal u0)
    u0
    (/ (* consumed u100) goal)
  )
)

;; Public Functions

(define-public (register-user (initial-goal uint))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? user-profiles caller)) err-already-registered)
    (asserts! (>= initial-goal min-daily-goal) err-invalid-amount)
    (asserts! (<= initial-goal max-daily-goal) err-invalid-amount)
    
    (map-set user-profiles caller {
      daily-goal: initial-goal,
      total-consumed: u0,
      consumption-count: u0,
      current-proximity: u5000,
      last-drink-block: stacks-block-height,
      registration-block: stacks-block-height,
      active: true
    })
    
    (map-set user-log-counter caller u0)
    (map-set user-proximity-counter caller u0)
    (var-set total-users (+ (var-get total-users) u1))
    
    (ok true)
  )
)

(define-public (set-daily-goal (new-goal uint))
  (let
    (
      (caller tx-sender)
      (profile (unwrap! (map-get? user-profiles caller) err-not-registered))
    )
    (asserts! (>= new-goal min-daily-goal) err-invalid-amount)
    (asserts! (<= new-goal max-daily-goal) err-invalid-amount)
    
    (map-set user-profiles caller (merge profile { daily-goal: new-goal }))
    (ok true)
  )
)

(define-public (log-consumption (amount uint))
  (let
    (
      (caller tx-sender)
      (profile (unwrap! (map-get? user-profiles caller) err-not-registered))
      (log-id (default-to u0 (map-get? user-log-counter caller)))
      (current-day (get-current-day))
      (current-proximity (get current-proximity profile))
      (meme-density (var-get global-meme-density))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount u2000) err-invalid-amount) ;; Max 2L per log
    
    ;; Update consumption log
    (map-set consumption-log
      { user: caller, log-id: log-id }
      {
        amount: amount,
        proximity: current-proximity,
        block-height: stacks-block-height,
        meme-density: meme-density
      }
    )
    
    ;; Update user profile
    (map-set user-profiles caller (merge profile {
      total-consumed: (+ (get total-consumed profile) amount),
      consumption-count: (+ (get consumption-count profile) u1),
      last-drink-block: stacks-block-height
    }))
    
    ;; Update daily stats
    (match (map-get? daily-stats { user: caller, day: current-day })
      existing-stats
        (map-set daily-stats
          { user: caller, day: current-day }
          {
            consumed: (+ (get consumed existing-stats) amount),
            goal: (get daily-goal profile),
            achievement-rate: (calculate-achievement-rate
              (+ (get consumed existing-stats) amount)
              (get daily-goal profile)
            )
          }
        )
      (map-set daily-stats
        { user: caller, day: current-day }
        {
          consumed: amount,
          goal: (get daily-goal profile),
          achievement-rate: (calculate-achievement-rate amount (get daily-goal profile))
        }
      )
    )
    
    (map-set user-log-counter caller (+ log-id u1))
    (ok log-id)
  )
)

(define-public (update-proximity (distance uint))
  (let
    (
      (caller tx-sender)
      (profile (unwrap! (map-get? user-profiles caller) err-not-registered))
      (entry-id (default-to u0 (map-get? user-proximity-counter caller)))
      (meme-density (var-get global-meme-density))
      (impact (calculate-impact-score distance meme-density))
    )
    (asserts! (<= distance max-proximity) err-invalid-proximity)
    
    (map-set proximity-history
      { user: caller, entry-id: entry-id }
      {
        distance: distance,
        block-height: stacks-block-height,
        impact-score: impact
      }
    )
    
    (map-set user-profiles caller (merge profile { current-proximity: distance }))
    (map-set user-proximity-counter caller (+ entry-id u1))
    
    (ok impact)
  )
)

(define-public (update-meme-density (new-density uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-density u200) err-invalid-amount)
    (var-set global-meme-density new-density)
    (ok true)
  )
)

(define-public (deactivate-account)
  (let
    (
      (caller tx-sender)
      (profile (unwrap! (map-get? user-profiles caller) err-not-registered))
    )
    (map-set user-profiles caller (merge profile { active: false }))
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-user-profile (user principal))
  (ok (unwrap! (map-get? user-profiles user) err-not-registered))
)

(define-read-only (get-intention-gap (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) err-not-registered))
      (current-day (get-current-day))
      (stats (map-get? daily-stats { user: user, day: current-day }))
    )
    (match stats
      day-stats
        (ok {
          goal: (get goal day-stats),
          consumed: (get consumed day-stats),
          gap: (if (>= (get consumed day-stats) (get goal day-stats))
                 u0
                 (- (get goal day-stats) (get consumed day-stats))),
          achievement-rate: (get achievement-rate day-stats)
        })
      (ok {
        goal: (get daily-goal profile),
        consumed: u0,
        gap: (get daily-goal profile),
        achievement-rate: u0
      })
    )
  )
)

(define-read-only (get-consumption-entry (user principal) (log-id uint))
  (ok (unwrap! (map-get? consumption-log { user: user, log-id: log-id }) err-no-data))
)

(define-read-only (get-proximity-entry (user principal) (entry-id uint))
  (ok (unwrap! (map-get? proximity-history { user: user, entry-id: entry-id }) err-no-data))
)

(define-read-only (get-daily-stats (user principal) (day uint))
  (ok (unwrap! (map-get? daily-stats { user: user, day: day }) err-no-data))
)

(define-read-only (get-hydration-stats (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) err-not-registered))
      (log-count (default-to u0 (map-get? user-log-counter user)))
      (avg-consumption (if (> log-count u0)
                         (/ (get total-consumed profile) log-count)
                         u0))
    )
    (ok {
      total-consumed: (get total-consumed profile),
      consumption-count: (get consumption-count profile),
      average-per-drink: avg-consumption,
      current-proximity: (get current-proximity profile),
      daily-goal: (get daily-goal profile),
      blocks-since-last-drink: (- stacks-block-height (get last-drink-block profile))
    })
  )
)

(define-read-only (get-total-users)
  (ok (var-get total-users))
)

(define-read-only (get-global-meme-density)
  (ok (var-get global-meme-density))
)

(define-read-only (get-user-log-count (user principal))
  (ok (default-to u0 (map-get? user-log-counter user)))
)

