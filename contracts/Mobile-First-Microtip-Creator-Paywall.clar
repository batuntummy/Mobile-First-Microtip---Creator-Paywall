(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-payment (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-amount (err u105))

(define-constant err-tier-not-found (err u106))
(define-constant err-subscription-active (err u107))
(define-constant subscription-duration  u4320)

(define-data-var platform-fee uint u25)

(define-map creators principal {
  username: (string-ascii 50),
  total-earnings: uint,
  content-count: uint,
  active: bool
})

(define-map content uint {
  creator: principal,
  title: (string-ascii 100),
  price: uint,
  unlocks: uint,
  created-at: uint,
  active: bool
})

(define-map content-access { content-id: uint, viewer: principal } {
  paid: bool,
  unlock-time: uint
})

(define-map creator-stats principal {
  total-revenue: uint,
  total-unlocks: uint,
  avg-price: uint
})

(define-data-var next-content-id uint u1)

(define-read-only (get-creator (creator principal))
  (map-get? creators creator))

(define-read-only (get-content (content-id uint))
  (map-get? content content-id))

(define-read-only (has-access (content-id uint) (viewer principal))
  (match (map-get? content-access { content-id: content-id, viewer: viewer })
    access (get paid access)
    false))

(define-read-only (get-content-stats (content-id uint))
  (match (get-content content-id)
    content-data (some {
      unlocks: (get unlocks content-data),
      price: (get price content-data),
      revenue: (* (get unlocks content-data) (get price content-data))
    })
    none))

(define-read-only (get-creator-earnings (creator principal))
  (match (get-creator creator)
    creator-data (get total-earnings creator-data)
    u0))

(define-read-only (get-platform-fee)
  (var-get platform-fee))

(define-public (register-creator (username (string-ascii 50)))
  (let ((creator tx-sender))
    (asserts! (is-none (get-creator creator)) err-already-exists)
    (map-set creators creator {
      username: username,
      total-earnings: u0,
      content-count: u0,
      active: true
    })
    (map-set creator-stats creator {
      total-revenue: u0,
      total-unlocks: u0,
      avg-price: u0
    })
    (ok true)))

(define-public (create-content (title (string-ascii 100)) (price uint))
  (let ((creator tx-sender)
        (content-id (var-get next-content-id)))
    (asserts! (is-some (get-creator creator)) err-not-found)
    (asserts! (> price u0) err-invalid-amount)
    (map-set content content-id {
      creator: creator,
      title: title,
      price: price,
      unlocks: u0,
      created-at: stacks-block-height,
      active: true
    })
    (map-set creators creator 
      (merge (unwrap! (get-creator creator) err-not-found)
        { content-count: (+ (get content-count (unwrap! (get-creator creator) err-not-found)) u1) }))
    (var-set next-content-id (+ content-id u1))
    (ok content-id)))

(define-public (unlock-content (content-id uint))
  (let ((content-data (unwrap! (get-content content-id) err-not-found))
        (viewer tx-sender)
        (price (get price content-data))
        (creator (get creator content-data))
        (fee (/ (* price (var-get platform-fee)) u1000)))
    (asserts! (get active content-data) err-not-found)
    (asserts! (not (has-access content-id viewer)) err-already-exists)
    (try! (stx-transfer? price viewer (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? (- price fee) tx-sender creator)))
    (map-set content-access { content-id: content-id, viewer: viewer } {
      paid: true,
      unlock-time: stacks-block-height
    })
    (map-set content content-id 
      (merge content-data { unlocks: (+ (get unlocks content-data) u1) }))
    (map-set creators creator
      (merge (unwrap! (get-creator creator) err-not-found)
        { total-earnings: (+ (get total-earnings (unwrap! (get-creator creator) err-not-found)) (- price fee)) }))
    (let ((current-stats (unwrap! (map-get? creator-stats creator) err-not-found)))
      (map-set creator-stats creator {
        total-revenue: (+ (get total-revenue current-stats) (- price fee)),
        total-unlocks: (+ (get total-unlocks current-stats) u1),
        avg-price: (/ (+ (get total-revenue current-stats) (- price fee)) 
                      (+ (get total-unlocks current-stats) u1))
      }))
    (ok true)))

(define-public (microtip-creator (creator principal) (amount uint))
  (let ((tipper tx-sender)
        (fee (/ (* amount (var-get platform-fee)) u1000)))
    (asserts! (is-some (get-creator creator)) err-not-found)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tipper (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? (- amount fee) tx-sender creator)))
    (map-set creators creator
      (merge (unwrap! (get-creator creator) err-not-found)
        { total-earnings: (+ (get total-earnings (unwrap! (get-creator creator) err-not-found)) (- amount fee)) }))
    (let ((current-stats (unwrap! (map-get? creator-stats creator) err-not-found)))
      (map-set creator-stats creator {
        total-revenue: (+ (get total-revenue current-stats) (- amount fee)),
        total-unlocks: (get total-unlocks current-stats),
        avg-price: (if (> (get total-unlocks current-stats) u0)
                      (/ (+ (get total-revenue current-stats) (- amount fee)) 
                         (get total-unlocks current-stats))
                      u0)
      }))
    (ok true)))

(define-public (update-content-price (content-id uint) (new-price uint))
  (let ((content-data (unwrap! (get-content content-id) err-not-found)))
    (asserts! (is-eq tx-sender (get creator content-data)) err-unauthorized)
    (asserts! (> new-price u0) err-invalid-amount)
    (map-set content content-id 
      (merge content-data { price: new-price }))
    (ok true)))

(define-public (deactivate-content (content-id uint))
  (let ((content-data (unwrap! (get-content content-id) err-not-found)))
    (asserts! (is-eq tx-sender (get creator content-data)) err-unauthorized)
    (map-set content content-id 
      (merge content-data { active: false }))
    (ok true)))

(define-public (withdraw-earnings)
  (let ((creator tx-sender)
        (creator-data (unwrap! (get-creator creator) err-not-found))
        (earnings (get total-earnings creator-data)))
    (asserts! (> earnings u0) err-invalid-amount)
    (try! (as-contract (stx-transfer? earnings tx-sender creator)))
    (map-set creators creator 
      (merge creator-data { total-earnings: u0 }))
    (ok earnings)))

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u100) err-invalid-amount)
    (var-set platform-fee new-fee)
    (ok true)))

(define-read-only (get-next-content-id)
  (var-get next-content-id))

(define-map subscription-tiers { creator: principal, tier-id: uint } {
  tier-name: (string-ascii 50),
  monthly-price: uint,
  benefits-count: uint,
  active-subs: uint,
  created-at: uint
})

(define-map active-subscriptions { subscriber: principal, creator: principal, tier-id: uint } {
  started-at: uint,
  expires-at: uint,
  total-paid: uint,
  auto-renew: bool
})

(define-map creator-tier-count principal uint)

(define-read-only (get-subscription-tier (creator principal) (tier-id uint))
  (map-get? subscription-tiers { creator: creator, tier-id: tier-id }))

(define-read-only (is-subscribed (subscriber principal) (creator principal) (tier-id uint))
  (match (map-get? active-subscriptions { subscriber: subscriber, creator: creator, tier-id: tier-id })
    sub-data (> (get expires-at sub-data) stacks-block-height)
    false))

(define-read-only (get-active-subscription (subscriber principal) (creator principal) (tier-id uint))
  (map-get? active-subscriptions { subscriber: subscriber, creator: creator, tier-id: tier-id }))

(define-public (create-subscription-tier (tier-name (string-ascii 50)) (monthly-price uint))
  (let ((creator tx-sender)
        (tier-id (default-to u0 (map-get? creator-tier-count creator))))
    (asserts! (is-some (get-creator creator)) err-not-found)
    (asserts! (> monthly-price u0) err-invalid-amount)
    (map-set subscription-tiers { creator: creator, tier-id: (+ tier-id u1) } {
      tier-name: tier-name,
      monthly-price: monthly-price,
      benefits-count: u0,
      active-subs: u0,
      created-at: stacks-block-height
    })
    (map-set creator-tier-count creator (+ tier-id u1))
    (ok (+ tier-id u1))))

(define-public (subscribe-to-tier (creator principal) (tier-id uint))
  (let ((subscriber tx-sender)
        (tier-data (unwrap! (get-subscription-tier creator tier-id) err-tier-not-found))
        (price (get monthly-price tier-data))
        (fee (/ (* price (var-get platform-fee)) u1000))
        (expiry-block (+ stacks-block-height subscription-duration)))
    (asserts! (is-some (get-creator creator)) err-not-found)
    (asserts! (not (is-subscribed subscriber creator tier-id)) err-subscription-active)
    (try! (stx-transfer? price subscriber (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? (- price fee) tx-sender creator)))
    (map-set active-subscriptions { subscriber: subscriber, creator: creator, tier-id: tier-id } {
      started-at: stacks-block-height,
      expires-at: expiry-block,
      total-paid: price,
      auto-renew: false
    })
    (map-set subscription-tiers { creator: creator, tier-id: tier-id }
      (merge tier-data { active-subs: (+ (get active-subs tier-data) u1) }))
    (map-set creators creator
      (merge (unwrap! (get-creator creator) err-not-found)
        { total-earnings: (+ (get total-earnings (unwrap! (get-creator creator) err-not-found)) (- price fee)) }))
    (ok expiry-block)))