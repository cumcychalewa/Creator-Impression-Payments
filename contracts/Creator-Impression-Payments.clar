(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-creator (err u101))
(define-constant err-invalid-impression (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-creator-exists (err u104))
(define-constant err-creator-not-found (err u105))
(define-constant err-invalid-amount (err u106))

(define-constant milestone-bronze u1000)
(define-constant milestone-silver u10000)
(define-constant milestone-gold u100000)
(define-constant milestone-platinum u1000000)

(define-constant multiplier-default u100)
(define-constant multiplier-bronze u110)
(define-constant multiplier-silver u125)
(define-constant multiplier-gold u150)
(define-constant multiplier-platinum u200)

(define-constant err-invalid-referral (err u107))
(define-constant err-self-referral (err u108))
(define-constant referral-commission-rate u5)

(define-data-var impression-rate uint u10)
(define-data-var min-impression-gap uint u10)
(define-data-var total-creators uint u0)

(define-map creators
    { creator: principal }
    {
        registered-at: uint,
        total-impressions: uint,
        total-earned: uint,
        active: bool
    }
)

(define-map impressions
    { creator: principal, impression-id: uint }
    {
        timestamp: uint,
        block-height: uint,
        amount-paid: uint,
        verified: bool
    }
)

(define-map creator-impression-count
    { creator: principal }
    { count: uint }
)

(define-read-only (get-creator (creator principal))
    (map-get? creators { creator: creator })
)

(define-read-only (get-impression (creator principal) (impression-id uint))
    (map-get? impressions { creator: creator, impression-id: impression-id })
)

(define-read-only (get-creator-impression-count (creator principal))
    (default-to u0 (get count (map-get? creator-impression-count { creator: creator })))
)

(define-read-only (get-impression-rate)
    (var-get impression-rate)
)

(define-read-only (get-contract-balance)
    (stx-get-balance (as-contract tx-sender))
)

(define-read-only (get-total-creators)
    (var-get total-creators)
)

(define-public (register-creator)
    (let ((creator tx-sender))
        (asserts! (is-none (map-get? creators { creator: creator })) err-creator-exists)
        (map-set creators
            { creator: creator }
            {
                registered-at: stacks-block-height,
                total-impressions: u0,
                total-earned: u0,
                active: true
            }
        )
        (map-set creator-impression-count { creator: creator } { count: u0 })
        (var-set total-creators (+ (var-get total-creators) u1))
        (ok true)
    )
)

(define-public (record-impression (creator principal))
    (let (
        (creator-data (unwrap! (map-get? creators { creator: creator }) err-creator-not-found))
        (impression-count (get-creator-impression-count creator))
        (current-height stacks-block-height)
        (payment-amount (var-get impression-rate))
    )
        (asserts! (get active creator-data) err-not-creator)
        (asserts! (>= (stx-get-balance (as-contract tx-sender)) payment-amount) err-insufficient-funds)
        
        (map-set impressions
            { creator: creator, impression-id: impression-count }
            {
                timestamp: (unwrap-panic (get-stacks-block-info? time current-height)),
                block-height: current-height,
                amount-paid: payment-amount,
                verified: true
            }
        )
        
        (map-set creator-impression-count 
            { creator: creator } 
            { count: (+ impression-count u1) }
        )
        
        (map-set creators
            { creator: creator }
            (merge creator-data {
                total-impressions: (+ (get total-impressions creator-data) u1),
                total-earned: (+ (get total-earned creator-data) payment-amount)
            })
        )
        
        (as-contract (stx-transfer? payment-amount tx-sender creator))
    )
)

(define-public (batch-record-impressions (creators-list (list 100 principal)))
    (ok (map record-impression creators-list))
)

(define-public (deactivate-creator)
    (let ((creator tx-sender))
        (match (map-get? creators { creator: creator })
            creator-data (begin
                (map-set creators
                    { creator: creator }
                    (merge creator-data { active: false })
                )
                (ok true)
            )
            err-creator-not-found
        )
    )
)

(define-public (reactivate-creator)
    (let ((creator tx-sender))
        (match (map-get? creators { creator: creator })
            creator-data (begin
                (map-set creators
                    { creator: creator }
                    (merge creator-data { active: true })
                )
                (ok true)
            )
            err-creator-not-found
        )
    )
)

(define-public (set-impression-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-rate u0) err-invalid-amount)
        (var-set impression-rate new-rate)
        (ok true)
    )
)

(define-public (set-min-impression-gap (new-gap uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set min-impression-gap new-gap)
        (ok true)
    )
)

(define-public (fund-contract)
    (let ((amount (stx-get-balance tx-sender)))
        (asserts! (> amount u0) err-invalid-amount)
        (stx-transfer? amount tx-sender (as-contract tx-sender))
    )
)

(define-public (withdraw-funds (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= amount (stx-get-balance (as-contract tx-sender))) err-insufficient-funds)
        (as-contract (stx-transfer? amount tx-sender recipient))
    )
)

(define-read-only (get-creator-stats (creator principal))
    (match (map-get? creators { creator: creator })
        creator-data (ok {
            registered-at: (get registered-at creator-data),
            total-impressions: (get total-impressions creator-data),
            total-earned: (get total-earned creator-data),
            active: (get active creator-data),
            impression-count: (get-creator-impression-count creator)
        })
        err-creator-not-found
    )
)

(define-read-only (calculate-earnings (impression-count uint))
    (* impression-count (var-get impression-rate))
)


(define-map creator-milestones
    { creator: principal }
    {
        current-tier: (string-ascii 10),
        multiplier: uint,
        last-milestone: uint
    }
)

(define-read-only (get-creator-milestone (creator principal))
    (default-to 
        { current-tier: "none", multiplier: multiplier-default, last-milestone: u0 }
        (map-get? creator-milestones { creator: creator })
    )
)

(define-read-only (calculate-milestone-tier (impression-count uint))
    (if (>= impression-count milestone-platinum)
        { tier: "platinum", multiplier: multiplier-platinum, threshold: milestone-platinum }
        (if (>= impression-count milestone-gold)
            { tier: "gold", multiplier: multiplier-gold, threshold: milestone-gold }
            (if (>= impression-count milestone-silver)
                { tier: "silver", multiplier: multiplier-silver, threshold: milestone-silver }
                (if (>= impression-count milestone-bronze)
                    { tier: "bronze", multiplier: multiplier-bronze, threshold: milestone-bronze }
                    { tier: "none", multiplier: multiplier-default, threshold: u0 }
                )
            )
        )
    )
)

(define-private (check-and-upgrade-milestone (creator principal) (total-impressions uint))
    (let (
        (current-milestone (get-creator-milestone creator))
        (new-tier-data (calculate-milestone-tier total-impressions))
    )
        (if (> (get multiplier new-tier-data) (get multiplier current-milestone))
            (map-set creator-milestones
                { creator: creator }
                {
                    current-tier: (get tier new-tier-data),
                    multiplier: (get multiplier new-tier-data),
                    last-milestone: (get threshold new-tier-data)
                }
            )
            false
        )
    )
)

(define-private (apply-milestone-multiplier (base-amount uint) (creator principal))
    (let ((milestone-data (get-creator-milestone creator)))
        (/ (* base-amount (get multiplier milestone-data)) u100)
    )
)


(define-map creator-referrals
    { creator: principal }
    { 
        referrer: (optional principal),
        referred-count: uint,
        total-referral-earnings: uint
    }
)

(define-map referrer-stats
    { referrer: principal }
    { 
        total-referred: uint,
        total-commission-earned: uint
    }
)

(define-read-only (get-referral-info (creator principal))
    (default-to 
        { referrer: none, referred-count: u0, total-referral-earnings: u0 }
        (map-get? creator-referrals { creator: creator })
    )
)

(define-read-only (get-referrer-stats (referrer principal))
    (default-to 
        { total-referred: u0, total-commission-earned: u0 }
        (map-get? referrer-stats { referrer: referrer })
    )
)

(define-public (register-creator-with-referral (referrer principal))
    (let ((creator tx-sender))
        (asserts! (is-none (map-get? creators { creator: creator })) err-creator-exists)
        (asserts! (not (is-eq creator referrer)) err-self-referral)
        (asserts! (is-some (map-get? creators { creator: referrer })) err-creator-not-found)
        
        (map-set creators
            { creator: creator }
            {
                registered-at: stacks-block-height,
                total-impressions: u0,
                total-earned: u0,
                active: true
            }
        )
        (map-set creator-impression-count { creator: creator } { count: u0 })
        (map-set creator-referrals 
            { creator: creator }
            { referrer: (some referrer), referred-count: u0, total-referral-earnings: u0 }
        )
        
        (match (map-get? referrer-stats { referrer: referrer })
            stats (map-set referrer-stats 
                { referrer: referrer }
                { 
                    total-referred: (+ (get total-referred stats) u1),
                    total-commission-earned: (get total-commission-earned stats)
                }
            )
            (map-set referrer-stats 
                { referrer: referrer }
                { total-referred: u1, total-commission-earned: u0 }
            )
        )
        
        (var-set total-creators (+ (var-get total-creators) u1))
        (ok true)
    )
)