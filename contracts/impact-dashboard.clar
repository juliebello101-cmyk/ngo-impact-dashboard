;; title: impact-dashboard
;; version: 2.0.0
;; summary: Milestone-based NGO Impact Measurement Dashboard
;; description: Smart contract for nonprofits to report verified outcomes and receive
;;              milestone-based fund releases through transparent verification

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-campaign-not-found (err u103))
(define-constant err-milestone-not-found (err u104))
(define-constant err-already-verified (err u105))
(define-constant err-already-completed (err u106))
(define-constant err-insufficient-balance (err u107))
(define-constant err-campaign-inactive (err u108))
(define-constant err-not-validator (err u109))
(define-constant err-invalid-threshold (err u110))
(define-constant err-milestone-pending (err u111))
(define-constant err-no-evidence (err u112))

;; data vars
(define-data-var campaign-nonce uint u0)
(define-data-var milestone-nonce uint u0)
(define-data-var verification-threshold uint u3)
(define-data-var platform-active bool true)

;; data maps
(define-map validators principal bool)

(define-map organizations
  principal
  {
    name: (string-utf8 100),
    registration-block: uint,
    campaigns-created: uint,
    milestones-completed: uint,
    total-funds-received: uint,
    reputation-score: uint,
    active: bool
  }
)

(define-map campaigns
  uint
  {
    organization: principal,
    title: (string-utf8 200),
    description: (string-utf8 1000),
    funding-target: uint,
    total-deposited: uint,
    total-released: uint,
    milestone-count: uint,
    completed-milestones: uint,
    active: bool,
    created-at: uint
  }
)

(define-map milestones
  uint
  {
    campaign-id: uint,
    description: (string-utf8 500),
    evidence-required: (string-utf8 200),
    fund-percentage: uint,
    evidence-submitted: (string-utf8 1000),
    verification-count: uint,
    rejections: uint,
    completed: bool,
    funds-released: uint,
    submitted-at: uint,
    completed-at: uint
  }
)

(define-map milestone-verifications
  { milestone-id: uint, validator: principal }
  { approved: bool, comment: (string-utf8 500), timestamp: uint }
)

(define-map campaign-contributions
  { campaign-id: uint, contributor: principal }
  uint
)

(define-map validator-stats
  principal
  {
    verifications-performed: uint,
    approvals-given: uint,
    rejections-given: uint,
    joined-at: uint
  }
)

;; private functions
(define-private (is-validator (address principal))
  (default-to false (map-get? validators address))
)

(define-private (calculate-milestone-funds (campaign-id uint) (percentage uint))
  (match (map-get? campaigns campaign-id)
    campaign
    (/ (* (get total-deposited campaign) percentage) u100)
    u0
  )
)

(define-private (has-validator-voted (milestone-id uint) (validator principal))
  (is-some (map-get? milestone-verifications { milestone-id: milestone-id, validator: validator }))
)

;; public functions - validator management
(define-public (add-validator (address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set validators address true)
    (map-set validator-stats address {
      verifications-performed: u0,
      approvals-given: u0,
      rejections-given: u0,
      joined-at: stacks-block-height
    })
    (ok true)
  )
)

(define-public (remove-validator (address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete validators address)
    (ok true)
  )
)

;; organization management
(define-public (register-organization (name (string-utf8 100)))
  (begin
    (asserts! (var-get platform-active) err-campaign-inactive)
    (map-set organizations tx-sender {
      name: name,
      registration-block: stacks-block-height,
      campaigns-created: u0,
      milestones-completed: u0,
      total-funds-received: u0,
      reputation-score: u100,
      active: true
    })
    (ok true)
  )
)

;; campaign management
(define-public (create-campaign
    (title (string-utf8 200))
    (description (string-utf8 1000))
    (funding-target uint)
  )
  (let
    (
      (campaign-id (+ (var-get campaign-nonce) u1))
      (org (unwrap! (map-get? organizations tx-sender) err-unauthorized))
    )
    (asserts! (get active org) err-campaign-inactive)
    (asserts! (> funding-target u0) err-invalid-amount)
    (map-set campaigns campaign-id {
      organization: tx-sender,
      title: title,
      description: description,
      funding-target: funding-target,
      total-deposited: u0,
      total-released: u0,
      milestone-count: u0,
      completed-milestones: u0,
      active: true,
      created-at: stacks-block-height
    })
    (map-set organizations tx-sender
      (merge org { campaigns-created: (+ (get campaigns-created org) u1) })
    )
    (var-set campaign-nonce campaign-id)
    (ok campaign-id)
  )
)

(define-public (add-milestone
    (campaign-id uint)
    (description (string-utf8 500))
    (evidence-required (string-utf8 200))
    (fund-percentage uint)
  )
  (let
    (
      (milestone-id (+ (var-get milestone-nonce) u1))
      (campaign (unwrap! (map-get? campaigns campaign-id) err-campaign-not-found))
    )
    (asserts! (is-eq tx-sender (get organization campaign)) err-unauthorized)
    (asserts! (get active campaign) err-campaign-inactive)
    (asserts! (and (> fund-percentage u0) (<= fund-percentage u100)) err-invalid-amount)
    (map-set milestones milestone-id {
      campaign-id: campaign-id,
      description: description,
      evidence-required: evidence-required,
      fund-percentage: fund-percentage,
      evidence-submitted: u"",
      verification-count: u0,
      rejections: u0,
      completed: false,
      funds-released: u0,
      submitted-at: u0,
      completed-at: u0
    })
    (map-set campaigns campaign-id
      (merge campaign { milestone-count: (+ (get milestone-count campaign) u1) })
    )
    (var-set milestone-nonce milestone-id)
    (ok milestone-id)
  )
)

;; funding operations
(define-public (contribute-to-campaign (campaign-id uint) (amount uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-campaign-not-found))
      (current-contribution (default-to u0 (map-get? campaign-contributions
        { campaign-id: campaign-id, contributor: tx-sender })))
    )
    (asserts! (get active campaign) err-campaign-inactive)
    (asserts! (> amount u0) err-invalid-amount)
    (map-set campaign-contributions
      { campaign-id: campaign-id, contributor: tx-sender }
      (+ current-contribution amount)
    )
    (map-set campaigns campaign-id
      (merge campaign { total-deposited: (+ (get total-deposited campaign) amount) })
    )
    (ok true)
  )
)

(define-public (submit-milestone-evidence
    (milestone-id uint)
    (evidence (string-utf8 1000))
  )
  (let
    (
      (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
      (campaign (unwrap! (map-get? campaigns (get campaign-id milestone)) err-campaign-not-found))
    )
    (asserts! (is-eq tx-sender (get organization campaign)) err-unauthorized)
    (asserts! (not (get completed milestone)) err-already-completed)
    (asserts! (> (len evidence) u0) err-no-evidence)
    (map-set milestones milestone-id
      (merge milestone {
        evidence-submitted: evidence,
        submitted-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; verification and fund release
(define-public (verify-milestone (milestone-id uint) (approve bool) (comment (string-utf8 500)))
  (let
    (
      (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
      (campaign (unwrap! (map-get? campaigns (get campaign-id milestone)) err-campaign-not-found))
      (validator-info (unwrap! (map-get? validator-stats tx-sender) err-not-validator))
    )
    (asserts! (is-validator tx-sender) err-not-validator)
    (asserts! (not (get completed milestone)) err-already-completed)
    (asserts! (> (len (get evidence-submitted milestone)) u0) err-no-evidence)
    (asserts! (not (has-validator-voted milestone-id tx-sender)) err-already-verified)
    (map-set milestone-verifications
      { milestone-id: milestone-id, validator: tx-sender }
      { approved: approve, comment: comment, timestamp: stacks-block-height }
    )
    (map-set validator-stats tx-sender
      (merge validator-info {
        verifications-performed: (+ (get verifications-performed validator-info) u1),
        approvals-given: (if approve
          (+ (get approvals-given validator-info) u1)
          (get approvals-given validator-info)),
        rejections-given: (if (not approve)
          (+ (get rejections-given validator-info) u1)
          (get rejections-given validator-info))
      })
    )
    (map-set milestones milestone-id
      (merge milestone {
        verification-count: (if approve
          (+ (get verification-count milestone) u1)
          (get verification-count milestone)),
        rejections: (if (not approve)
          (+ (get rejections milestone) u1)
          (get rejections milestone))
      })
    )
    (ok true)
  )
)

(define-public (release-milestone-funds (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
      (campaign (unwrap! (map-get? campaigns (get campaign-id milestone)) err-campaign-not-found))
      (organization (unwrap! (map-get? organizations (get organization campaign)) err-unauthorized))
      (threshold (var-get verification-threshold))
      (fund-amount (calculate-milestone-funds (get campaign-id milestone) (get fund-percentage milestone)))
    )
    (asserts! (not (get completed milestone)) err-already-completed)
    (asserts! (>= (get verification-count milestone) threshold) err-milestone-pending)
    (asserts! (>= (get total-deposited campaign) (+ (get total-released campaign) fund-amount)) err-insufficient-balance)
    (map-set milestones milestone-id
      (merge milestone {
        completed: true,
        funds-released: fund-amount,
        completed-at: stacks-block-height
      })
    )
    (map-set campaigns (get campaign-id milestone)
      (merge campaign {
        total-released: (+ (get total-released campaign) fund-amount),
        completed-milestones: (+ (get completed-milestones campaign) u1)
      })
    )
    (map-set organizations (get organization campaign)
      (merge organization {
        milestones-completed: (+ (get milestones-completed organization) u1),
        total-funds-received: (+ (get total-funds-received organization) fund-amount),
        reputation-score: (+ (get reputation-score organization) u10)
      })
    )
    (ok fund-amount)
  )
)

(define-public (update-campaign-status (campaign-id uint) (active bool))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-campaign-not-found))
    )
    (asserts! (is-eq tx-sender (get organization campaign)) err-unauthorized)
    (map-set campaigns campaign-id (merge campaign { active: active }))
    (ok true)
  )
)

(define-public (set-verification-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-threshold u0) err-invalid-threshold)
    (var-set verification-threshold new-threshold)
    (ok true)
  )
)

;; read-only functions
(define-read-only (get-organization (org principal))
  (ok (map-get? organizations org))
)

(define-read-only (get-campaign (campaign-id uint))
  (ok (map-get? campaigns campaign-id))
)

(define-read-only (get-milestone (milestone-id uint))
  (ok (map-get? milestones milestone-id))
)

(define-read-only (get-milestone-verification (milestone-id uint) (validator principal))
  (ok (map-get? milestone-verifications { milestone-id: milestone-id, validator: validator }))
)

(define-read-only (get-campaign-contribution (campaign-id uint) (contributor principal))
  (ok (map-get? campaign-contributions { campaign-id: campaign-id, contributor: contributor }))
)

(define-read-only (get-validator-stats (validator principal))
  (ok (map-get? validator-stats validator))
)

(define-read-only (is-authorized-validator (address principal))
  (ok (is-validator address))
)

(define-read-only (get-current-threshold)
  (ok (var-get verification-threshold))
)

(define-read-only (get-platform-status)
  (ok (var-get platform-active))
)

(define-read-only (get-campaign-progress (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign
    (ok {
      campaign-id: campaign-id,
      funding-target: (get funding-target campaign),
      total-deposited: (get total-deposited campaign),
      total-released: (get total-released campaign),
      available-balance: (- (get total-deposited campaign) (get total-released campaign)),
      milestone-count: (get milestone-count campaign),
      completed-milestones: (get completed-milestones campaign),
      completion-percentage: (if (> (get milestone-count campaign) u0)
        (/ (* (get completed-milestones campaign) u100) (get milestone-count campaign))
        u0),
      funding-percentage: (if (> (get funding-target campaign) u0)
        (/ (* (get total-deposited campaign) u100) (get funding-target campaign))
        u0)
    })
    err-campaign-not-found
  )
)

(define-read-only (get-milestone-status (milestone-id uint))
  (match (map-get? milestones milestone-id)
    milestone
    (ok {
      milestone-id: milestone-id,
      campaign-id: (get campaign-id milestone),
      completed: (get completed milestone),
      verification-count: (get verification-count milestone),
      rejections: (get rejections milestone),
      threshold: (var-get verification-threshold),
      can-release: (and
        (not (get completed milestone))
        (>= (get verification-count milestone) (var-get verification-threshold))),
      funds-released: (get funds-released milestone),
      has-evidence: (> (len (get evidence-submitted milestone)) u0)
    })
    err-milestone-not-found
  )
)

(define-read-only (get-organization-reputation (org principal))
  (match (map-get? organizations org)
    organization
    (ok {
      name: (get name organization),
      campaigns-created: (get campaigns-created organization),
      milestones-completed: (get milestones-completed organization),
      total-funds-received: (get total-funds-received organization),
      reputation-score: (get reputation-score organization),
      active: (get active organization)
    })
    err-unauthorized
  )
)

