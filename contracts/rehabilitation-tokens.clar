;; ReForm Rehabilitation Tokens Contract
;; A comprehensive token system for tracking and rewarding prisoner rehabilitation progress

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-USER-NOT-FOUND (err u104))
(define-constant ERR-ALREADY-EXISTS (err u105))
(define-constant ERR-CONTRACT-PAUSED (err u106))
(define-constant ERR-INVALID-RECIPIENT (err u107))
(define-constant ERR-TRANSFER-FAILED (err u108))
(define-constant ERR-REDEMPTION-FAILED (err u109))
(define-constant ERR-INVALID-PROGRAM-TYPE (err u110))

;; Data Variables
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var total-supply uint u0)
(define-data-var is-paused bool false)
(define-data-var next-transaction-id uint u1)

;; Token reward rates for different program types
(define-data-var basic-participation-rate uint u10)
(define-data-var milestone-achievement-rate uint u75)
(define-data-var program-completion-rate uint u500)
(define-data-var good-behavior-rate uint u25)
(define-data-var community-service-rate uint u30)

;; Data Maps
(define-map token-balances principal uint)
(define-map authorized-staff principal bool)
(define-map user-profiles 
  principal 
  {
    total-earned: uint,
    total-redeemed: uint,
    programs-completed: uint,
    last-activity: uint,
    status: (string-ascii 20)
  }
)

(define-map transaction-log
  uint
  {
    user: principal,
    transaction-type: (string-ascii 20),
    amount: uint,
    reason: (string-ascii 100),
    timestamp: uint,
    burn-block-height: uint
  }
)

(define-map program-participation
  { user: principal, program-type: (string-ascii 30) }
  {
    sessions-attended: uint,
    milestones-completed: uint,
    total-tokens-earned: uint,
    start-date: uint,
    completion-date: (optional uint)
  }
)

(define-map redemption-history
  uint
  {
    user: principal,
    amount: uint,
    purpose: (string-ascii 50),
    timestamp: uint,
    approved-by: principal
  }
)

;; Private Functions
(define-private (is-authorized)
  (or (is-eq tx-sender (var-get contract-admin))
      (default-to false (map-get? authorized-staff tx-sender))
  )
)

(define-private (log-transaction (user principal) (tx-type (string-ascii 20)) (amount uint) (reason (string-ascii 100)))
  (let ((tx-id (var-get next-transaction-id)))
    (map-set transaction-log tx-id {
      user: user,
      transaction-type: tx-type,
      amount: amount,
      reason: reason,
      timestamp: burn-block-height,
      burn-block-height: burn-block-height
    })
    (var-set next-transaction-id (+ tx-id u1))
    (ok tx-id)
  )
)

(define-private (update-user-profile (user principal) (earned uint) (redeemed uint))
  (let ((current-profile (default-to
    { total-earned: u0, total-redeemed: u0, programs-completed: u0, last-activity: u0, status: "active" }
    (map-get? user-profiles user)
  )))
    (map-set user-profiles user {
      total-earned: (+ (get total-earned current-profile) earned),
      total-redeemed: (+ (get total-redeemed current-profile) redeemed),
      programs-completed: (get programs-completed current-profile),
      last-activity: burn-block-height,
      status: (get status current-profile)
    })
    (ok true)
  )
)

(define-private (calculate-token-reward (program-type (string-ascii 30)) (quantity uint))
  (if (is-eq program-type "basic-participation")
    (* (var-get basic-participation-rate) quantity)
    (if (is-eq program-type "milestone-achievement")
      (* (var-get milestone-achievement-rate) quantity)
      (if (is-eq program-type "program-completion")
        (* (var-get program-completion-rate) quantity)
        (if (is-eq program-type "good-behavior")
          (* (var-get good-behavior-rate) quantity)
          (if (is-eq program-type "community-service")
            (* (var-get community-service-rate) quantity)
            u0
          )
        )
      )
    )
  )
)

;; Public Functions - Administrative
(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (var-set contract-admin new-admin)
    (print { action: "admin-updated", new-admin: new-admin, updated-by: tx-sender })
    (ok true)
  )
)

(define-public (add-authorized-staff (staff-member principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (map-set authorized-staff staff-member true)
    (print { action: "staff-authorized", staff-member: staff-member })
    (ok true)
  )
)

(define-public (remove-authorized-staff (staff-member principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (map-delete authorized-staff staff-member)
    (print { action: "staff-deauthorized", staff-member: staff-member })
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (var-set is-paused true)
    (print { action: "contract-paused", paused-by: tx-sender })
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (var-set is-paused false)
    (print { action: "contract-unpaused", unpaused-by: tx-sender })
    (ok true)
  )
)

(define-public (update-token-rate (program-type (string-ascii 30)) (new-rate uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> new-rate u0) ERR-INVALID-AMOUNT)
    
    (asserts! (or
      (is-eq program-type "basic-participation")
      (is-eq program-type "milestone-achievement")
      (is-eq program-type "program-completion")
      (is-eq program-type "good-behavior")
      (is-eq program-type "community-service")
    ) ERR-INVALID-PROGRAM-TYPE)
    
    (if (is-eq program-type "basic-participation")
      (var-set basic-participation-rate new-rate)
      (if (is-eq program-type "milestone-achievement")
        (var-set milestone-achievement-rate new-rate)
        (if (is-eq program-type "program-completion")
          (var-set program-completion-rate new-rate)
          (if (is-eq program-type "good-behavior")
            (var-set good-behavior-rate new-rate)
            (var-set community-service-rate new-rate)
          )
        )
      )
    )
    
    (print { action: "token-rate-updated", program-type: program-type, new-rate: new-rate })
    (ok true)
  )
)

;; Public Functions - Token Operations
(define-public (mint-tokens (recipient principal) (program-type (string-ascii 30)) (quantity uint) (reason (string-ascii 100)))
  (let ((token-amount (calculate-token-reward program-type quantity)))
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> token-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (not (is-eq recipient tx-sender)) ERR-INVALID-RECIPIENT)
    
    ;; Update recipient balance
    (map-set token-balances recipient 
      (+ (default-to u0 (map-get? token-balances recipient)) token-amount))
    
    ;; Update total supply
    (var-set total-supply (+ (var-get total-supply) token-amount))
    
    ;; Update user profile
    (unwrap! (update-user-profile recipient token-amount u0) ERR-TRANSFER-FAILED)
    
    ;; Log transaction
    (unwrap! (log-transaction recipient "mint" token-amount reason) ERR-TRANSFER-FAILED)
    
    ;; Update program participation
    (let ((current-participation (default-to { sessions-attended: u0, milestones-completed: u0, total-tokens-earned: u0, start-date: burn-block-height, completion-date: none }
          (map-get? program-participation { user: recipient, program-type: program-type }))))
      (map-set program-participation { user: recipient, program-type: program-type }
        (merge current-participation { 
          sessions-attended: (+ (get sessions-attended current-participation) u1),
          total-tokens-earned: (+ (get total-tokens-earned current-participation) token-amount)
        })
      )
    )
    
    (print { action: "tokens-minted", recipient: recipient, amount: token-amount, program-type: program-type, reason: reason })
    (ok token-amount)
  )
)

(define-public (transfer-tokens (sender principal) (recipient principal) (amount uint))
  (let ((sender-balance (default-to u0 (map-get? token-balances sender))))
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (not (is-eq sender recipient)) ERR-INVALID-RECIPIENT)
    
    ;; Update balances
    (map-set token-balances sender (- sender-balance amount))
    (map-set token-balances recipient 
      (+ (default-to u0 (map-get? token-balances recipient)) amount))
    
    ;; Log transaction
    (unwrap! (log-transaction sender "transfer-out" amount "token-transfer") ERR-TRANSFER-FAILED)
    (unwrap! (log-transaction recipient "transfer-in" amount "token-transfer") ERR-TRANSFER-FAILED)
    
    (print { action: "tokens-transferred", sender: sender, recipient: recipient, amount: amount })
    (ok true)
  )
)

(define-public (redeem-tokens (user principal) (amount uint) (purpose (string-ascii 50)))
  (let ((user-balance (default-to u0 (map-get? token-balances user)))
        (redemption-id (var-get next-transaction-id)))
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= user-balance amount) ERR-INSUFFICIENT-BALANCE)
    
    ;; Deduct tokens from user balance
    (map-set token-balances user (- user-balance amount))
    
    ;; Update total supply
    (var-set total-supply (- (var-get total-supply) amount))
    
    ;; Update user profile
    (unwrap! (update-user-profile user u0 amount) ERR-REDEMPTION-FAILED)
    
    ;; Log transaction
    (unwrap! (log-transaction user "redemption" amount purpose) ERR-REDEMPTION-FAILED)
    
    ;; Record redemption history
    (map-set redemption-history redemption-id {
      user: user,
      amount: amount,
      purpose: purpose,
      timestamp: burn-block-height,
      approved-by: tx-sender
    })
    
    (print { action: "tokens-redeemed", user: user, amount: amount, purpose: purpose })
    (ok redemption-id)
  )
)

(define-public (complete-program (user principal) (program-type (string-ascii 30)))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    
    ;; Update program participation with completion date
    (map-set program-participation { user: user, program-type: program-type }
      (merge
        (default-to { sessions-attended: u0, milestones-completed: u0, total-tokens-earned: u0, start-date: burn-block-height, completion-date: none }
          (map-get? program-participation { user: user, program-type: program-type }))
        { completion-date: (some burn-block-height) }
      )
    )
    
    ;; Update user profile with program completion
    (let ((current-profile (default-to
      { total-earned: u0, total-redeemed: u0, programs-completed: u0, last-activity: u0, status: "active" }
      (map-get? user-profiles user)
    )))
      (map-set user-profiles user {
        total-earned: (get total-earned current-profile),
        total-redeemed: (get total-redeemed current-profile),
        programs-completed: (+ (get programs-completed current-profile) u1),
        last-activity: burn-block-height,
        status: (get status current-profile)
      })
    )
    
    (print { action: "program-completed", user: user, program-type: program-type })
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-balance (user principal))
  (default-to u0 (map-get? token-balances user))
)

(define-read-only (get-total-supply)
  (var-get total-supply)
)

(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

(define-read-only (is-contract-paused)
  (var-get is-paused)
)

(define-read-only (is-staff-authorized (staff-member principal))
  (default-to false (map-get? authorized-staff staff-member))
)

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

(define-read-only (get-transaction-log (tx-id uint))
  (map-get? transaction-log tx-id)
)

(define-read-only (get-program-participation (user principal) (program-type (string-ascii 30)))
  (map-get? program-participation { user: user, program-type: program-type })
)

(define-read-only (get-redemption-history (redemption-id uint))
  (map-get? redemption-history redemption-id)
)

(define-read-only (get-token-rates)
  {
    basic-participation: (var-get basic-participation-rate),
    milestone-achievement: (var-get milestone-achievement-rate),
    program-completion: (var-get program-completion-rate),
    good-behavior: (var-get good-behavior-rate),
    community-service: (var-get community-service-rate)
  }
)

;; Initialize contract
(begin
  (print { action: "contract-deployed", deployer: CONTRACT-OWNER, timestamp: burn-block-height })
)

;; title: rehabilitation-tokens
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

