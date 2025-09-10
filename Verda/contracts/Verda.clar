;; Verda Smart Contract
;; An environmental impact-based token system for green initiatives on Stacks blockchain

;; Constants
(define-constant ECOSYSTEM-GUARDIAN tx-sender)
(define-constant ERR-GUARDIAN-ONLY (err u200))
(define-constant ERR-LOW-IMPACT-SCORE (err u201))
(define-constant ERR-REWARDS-CLAIMED (err u202))
(define-constant ERR-INVALID-CARBON-OFFSET (err u203))
(define-constant ERR-ACTIVIST-NOT-REGISTERED (err u204))
(define-constant ERR-SUSTAINABILITY-THRESHOLD-UNMET (err u205))

;; Token trait implementation
(define-fungible-token eco-credits)

;; Data Variables
(define-data-var carbon-credits-issued uint u0)
(define-data-var minimum-impact-rating uint u50)
(define-data-var base-reward-credits uint u100)

;; Data Maps
(define-map eco-activist-ratings principal uint)
(define-map carbon-offset-history principal uint)
(define-map sustainability-auditors principal bool)
(define-map environmental-profile principal 
  {
    impact-rating: uint,
    total-projects: uint,
    successful-initiatives: uint,
    last-assessment: uint
  }
)

;; Private Functions
(define-private (is-ecosystem-guardian)
  (is-eq tx-sender ECOSYSTEM-GUARDIAN)
)

(define-private (check-certified-auditor (activist principal))
  (default-to false (map-get? sustainability-auditors activist))
)

(define-private (calculate-eco-rewards (impact-rating uint))
  (let ((base-credits (var-get base-reward-credits)))
    (if (>= impact-rating u90)
      (* base-credits u3)
      (if (>= impact-rating u70)
        (* base-credits u2)
        base-credits
      )
    )
  )
)

;; Public Functions

;; Register environmental activist
(define-public (register-eco-activist (activist principal) (initial-rating uint))
  (begin
    (asserts! (is-ecosystem-guardian) ERR-GUARDIAN-ONLY)
    (asserts! (<= initial-rating u100) ERR-INVALID-CARBON-OFFSET)
    (map-set eco-activist-ratings activist initial-rating)
    (map-set environmental-profile activist 
      {
        impact-rating: initial-rating,
        total-projects: u0,
        successful-initiatives: u0,
        last-assessment: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Certify sustainability auditor
(define-public (certify-auditor (auditor principal))
  (begin
    (asserts! (is-ecosystem-guardian) ERR-GUARDIAN-ONLY)
    (map-set sustainability-auditors auditor true)
    (ok true)
  )
)

;; Revoke auditor certification
(define-public (revoke-auditor-status (auditor principal))
  (begin
    (asserts! (is-ecosystem-guardian) ERR-GUARDIAN-ONLY)
    (map-delete sustainability-auditors auditor)
    (ok true)
  )
)

;; Update environmental impact rating (auditors only)
(define-public (assess-environmental-impact (activist principal) (new-rating uint) (project-successful bool))
  (let (
    (current-profile (unwrap! (map-get? environmental-profile activist) ERR-ACTIVIST-NOT-REGISTERED))
    (total-projects (get total-projects current-profile))
    (successful-count (get successful-initiatives current-profile))
  )
    (asserts! (check-certified-auditor tx-sender) ERR-GUARDIAN-ONLY)
    (asserts! (<= new-rating u100) ERR-INVALID-CARBON-OFFSET)
    
    (map-set eco-activist-ratings activist new-rating)
    (map-set environmental-profile activist 
      {
        impact-rating: new-rating,
        total-projects: (+ total-projects u1),
        successful-initiatives: (if project-successful (+ successful-count u1) successful-count),
        last-assessment: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Claim eco-credits based on impact rating
(define-public (claim-eco-rewards)
  (let (
    (impact-score (unwrap! (map-get? eco-activist-ratings tx-sender) ERR-ACTIVIST-NOT-REGISTERED))
    (reward-amount (calculate-eco-rewards impact-score))
    (already-claimed (default-to u0 (map-get? carbon-offset-history tx-sender)))
  )
    (asserts! (>= impact-score (var-get minimum-impact-rating)) ERR-SUSTAINABILITY-THRESHOLD-UNMET)
    (asserts! (is-eq already-claimed u0) ERR-REWARDS-CLAIMED)
    
    (try! (ft-mint? eco-credits reward-amount tx-sender))
    (map-set carbon-offset-history tx-sender reward-amount)
    (var-set carbon-credits-issued (+ (var-get carbon-credits-issued) reward-amount))
    (ok reward-amount)
  )
)

;; Transfer eco-credits
(define-public (transfer-credits (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-GUARDIAN-ONLY)
    (ft-transfer? eco-credits amount sender recipient)
  )
)

;; Retire eco-credits (carbon offsetting)
(define-public (retire-credits (amount uint))
  (begin
    (try! (ft-burn? eco-credits amount tx-sender))
    (var-set carbon-credits-issued (- (var-get carbon-credits-issued) amount))
    (ok true)
  )
)

;; Update minimum impact threshold (guardian only)
(define-public (set-impact-threshold (new-threshold uint))
  (begin
    (asserts! (is-ecosystem-guardian) ERR-GUARDIAN-ONLY)
    (asserts! (<= new-threshold u100) ERR-INVALID-CARBON-OFFSET)
    (var-set minimum-impact-rating new-threshold)
    (ok true)
  )
)

;; Update base reward amount (guardian only)
(define-public (set-base-rewards (new-amount uint))
  (begin
    (asserts! (is-ecosystem-guardian) ERR-GUARDIAN-ONLY)
    (asserts! (> new-amount u0) ERR-INVALID-CARBON-OFFSET)
    (var-set base-reward-credits new-amount)
    (ok true)
  )
)

;; Read-only Functions

;; Get activist impact rating
(define-read-only (get-impact-rating (activist principal))
  (map-get? eco-activist-ratings activist)
)

;; Get environmental profile
(define-read-only (get-environmental-profile (activist principal))
  (map-get? environmental-profile activist)
)

;; Get carbon offset history
(define-read-only (get-offset-history (activist principal))
  (map-get? carbon-offset-history activist)
)

;; Get credit balance
(define-read-only (get-credit-balance (activist principal))
  (ft-get-balance eco-credits activist)
)

;; Get total credits issued
(define-read-only (get-total-credits-issued)
  (var-get carbon-credits-issued)
)

;; Get minimum impact threshold
(define-read-only (get-impact-threshold)
  (var-get minimum-impact-rating)
)

;; Get base reward amount
(define-read-only (get-base-rewards)
  (var-get base-reward-credits)
)

;; Check if user is certified auditor
(define-read-only (is-certified-auditor (activist principal))
  (default-to false (map-get? sustainability-auditors activist))
)

;; Get token name
(define-read-only (get-name)
  (ok "EcoVault Credits")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "EVC")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u6)
)

;; Get token URI
(define-read-only (get-token-uri)
  (ok (some "https://ecovault.green/credit-metadata"))
)