;; Prism - Collective Intelligence Platform
;; A Bitcoin-secured platform for collaborative decision-making and distributed consensus building

;; Constants
(define-constant PLATFORM_MODERATOR tx-sender)
(define-constant ERR_PERMISSION_DENIED (err u400))
(define-constant ERR_INITIATIVE_NOT_FOUND (err u401))
(define-constant ERR_DUPLICATE_SIGNAL (err u402))
(define-constant ERR_CONSENSUS_CLOSED (err u403))
(define-constant ERR_INSUFFICIENT_CREDIBILITY (err u404))
(define-constant ERR_INVALID_DURATION (err u405))

;; Data Variables
(define-data-var initiative-counter uint u0)
(define-data-var min-credibility-threshold uint u100)
(define-data-var consensus-window uint u1008) ;; ~1 week in blocks

;; Data Maps
(define-map collective-initiatives
  uint
  {
    topic: (string-ascii 100),
    rationale: (string-ascii 500),
    originator: principal,
    launched-block: uint,
    expires-block: uint,
    support-signals: uint,
    dissent-signals: uint,
    resolved: bool,
    domain: (string-ascii 20) ;; "strategy", "operations", "resources"
  }
)

(define-map participant-signals
  {initiative-id: uint, participant: principal}
  {signal: bool, credibility-weight: uint}
)

(define-map participant-credibility
  principal
  uint
)

(define-map participant-profiles
  principal
  {
    alias: (string-ascii 50),
    summary: (string-ascii 200),
    onboarded-block: uint,
    insight-count: uint
  }
)

(define-map collective-insights
  uint
  {
    contributor: principal,
    insight: (string-ascii 500),
    published-at: uint,
    resonance: uint,
    linked-initiative: (optional uint)
  }
)

(define-data-var insight-counter uint u0)

;; Credibility Management
(define-public (seed-credibility (amount uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_MODERATOR) ERR_PERMISSION_DENIED)
    (map-set participant-credibility tx-sender amount)
    (ok true)
  )
)

(define-private (boost-credibility (participant principal) (points uint))
  (let ((current-credibility (default-to u0 (map-get? participant-credibility participant))))
    (map-set participant-credibility participant (+ current-credibility points))
    true
  )
)

(define-read-only (get-participant-credibility (participant principal))
  (default-to u0 (map-get? participant-credibility participant))
)

;; Participant Profile Management
(define-public (establish-profile (alias (string-ascii 50)) (summary (string-ascii 200)))
  (let ((onboard-block stacks-block-height))
    (begin
      (map-set participant-profiles tx-sender {
        alias: alias,
        summary: summary,
        onboarded-block: onboard-block,
        insight-count: u0
      })
      (map-set participant-credibility tx-sender u10) ;; Initial credibility
      (ok true)
    )
  )
)

(define-read-only (get-participant-profile (participant principal))
  (map-get? participant-profiles participant)
)

;; Initiative System
(define-public (launch-initiative 
  (topic (string-ascii 100)) 
  (rationale (string-ascii 500))
  (domain (string-ascii 20)))
  (let (
    (initiative-id (+ (var-get initiative-counter) u1))
    (sender-credibility (get-participant-credibility tx-sender))
    (launched-block stacks-block-height)
    (expires-block (+ stacks-block-height (var-get consensus-window)))
  )
    (asserts! (>= sender-credibility (var-get min-credibility-threshold)) ERR_INSUFFICIENT_CREDIBILITY)
    (map-set collective-initiatives initiative-id {
      topic: topic,
      rationale: rationale,
      originator: tx-sender,
      launched-block: launched-block,
      expires-block: expires-block,
      support-signals: u0,
      dissent-signals: u0,
      resolved: false,
      domain: domain
    })
    (var-set initiative-counter initiative-id)
    (ok initiative-id)
  )
)

(define-public (send-signal (initiative-id uint) (signal bool))
  (let (
    (initiative (unwrap! (map-get? collective-initiatives initiative-id) ERR_INITIATIVE_NOT_FOUND))
    (sender-credibility (get-participant-credibility tx-sender))
    (current-block stacks-block-height)
  )
    (asserts! (<= current-block (get expires-block initiative)) ERR_CONSENSUS_CLOSED)
    (asserts! (is-none (map-get? participant-signals {initiative-id: initiative-id, participant: tx-sender})) ERR_DUPLICATE_SIGNAL)
    
    ;; Record the signal
    (map-set participant-signals {initiative-id: initiative-id, participant: tx-sender} {signal: signal, credibility-weight: sender-credibility})
    
    ;; Update initiative signal counts
    (map-set collective-initiatives initiative-id 
      (if signal
        (merge initiative {support-signals: (+ (get support-signals initiative) sender-credibility)})
        (merge initiative {dissent-signals: (+ (get dissent-signals initiative) sender-credibility)})
      )
    )
    
    ;; Award participation credibility
    (boost-credibility tx-sender u1)
    (ok true)
  )
)

;; Collective Intelligence Features
(define-public (share-insight (insight (string-ascii 500)) (linked-initiative (optional uint)))
  (let (
    (insight-id (+ (var-get insight-counter) u1))
    (participant-profile (unwrap! (get-participant-profile tx-sender) (err u406)))
  )
    (map-set collective-insights insight-id {
      contributor: tx-sender,
      insight: insight,
      published-at: stacks-block-height,
      resonance: u0,
      linked-initiative: linked-initiative
    })
    
    ;; Update participant's insight count
    (map-set participant-profiles tx-sender (merge participant-profile {insight-count: (+ (get insight-count participant-profile) u1)}))
    
    (var-set insight-counter insight-id)
    (boost-credibility tx-sender u2) ;; Award credibility for contributing insights
    (ok insight-id)
  )
)

(define-public (resonate-with-insight (insight-id uint))
  (let ((insight (unwrap! (map-get? collective-insights insight-id) (err u407))))
    (map-set collective-insights insight-id (merge insight {resonance: (+ (get resonance insight) u1)}))
    (boost-credibility (get contributor insight) u1) ;; Award credibility to insight contributor
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-initiative (initiative-id uint))
  (map-get? collective-initiatives initiative-id)
)

(define-read-only (get-signal-record (initiative-id uint) (participant principal))
  (map-get? participant-signals {initiative-id: initiative-id, participant: participant})
)

(define-read-only (get-insight (insight-id uint))
  (map-get? collective-insights insight-id)
)

(define-read-only (get-initiative-count)
  (var-get initiative-counter)
)

(define-read-only (get-insight-count)
  (var-get insight-counter)
)

;; Administrative functions
(define-public (adjust-credibility-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_MODERATOR) ERR_PERMISSION_DENIED)
    (ok (var-set min-credibility-threshold new-threshold))
  )
)

(define-public (adjust-consensus-window (new-window uint))
  (begin
    (asserts! (is-eq tx-sender PLATFORM_MODERATOR) ERR_PERMISSION_DENIED)
    (asserts! (> new-window u0) ERR_INVALID_DURATION)
    (ok (var-set consensus-window new-window))
  )
)