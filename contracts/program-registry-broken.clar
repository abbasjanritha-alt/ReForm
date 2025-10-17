;; ReForm Program Registry Contract
;; A comprehensive system for managing rehabilitation programs and participant enrollment

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u200))
(define-constant ERR-NOT-AUTHORIZED (err u201))
(define-constant ERR-PROGRAM-NOT-FOUND (err u202))
(define-constant ERR-ALREADY-ENROLLED (err u203))
(define-constant ERR-NOT-ENROLLED (err u204))
(define-constant ERR-PROGRAM-FULL (err u205))
(define-constant ERR-INVALID-PROGRAM-DATA (err u206))
(define-constant ERR-PROGRAM-INACTIVE (err u207))
(define-constant ERR-CONTRACT-PAUSED (err u208))
(define-constant ERR-PARTICIPANT-NOT-FOUND (err u209))
(define-constant ERR-INVALID-STATUS (err u210))

;; Data Variables
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var next-program-id uint u1)
(define-data-var next-enrollment-id uint u1)
(define-data-var is-paused bool false)
(define-data-var total-programs uint u0)
(define-data-var total-enrollments uint u0)

;; Data Maps
(define-map authorized-staff principal bool)
(define-map program-coordinators principal bool)

(define-map rehabilitation-programs
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    program-type: (string-ascii 30),
    duration-weeks: uint,
    max-participants: uint,
    current-participants: uint,
    token-reward-per-session: uint,
    milestone-rewards: uint,
    completion-bonus: uint,
    requirements: (string-ascii 150),
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint,
    start-date: uint,
    end-date: (optional uint)
  }
)

(define-map program-enrollments
  uint
  {
    user: principal,
    program-id: uint,
    enrollment-date: uint,
    status: (string-ascii 20),
    sessions-completed: uint,
    milestones-achieved: uint,
    completion-date: (optional uint),
    dropout-date: (optional uint),
    dropout-reason: (optional (string-ascii 100)),
    final-score: (optional uint)
  }
)

(define-map user-program-enrollment
  { user: principal, program-id: uint }
  uint
)

(define-map participant-progress
  { user: principal, program-id: uint }
  {
    attendance-rate: uint,
    behavior-score: uint,
    skill-assessments: uint,
    peer-evaluations: uint,
    staff-ratings: uint,
    last-updated: uint
  }
)

(define-map program-statistics
  uint
  {
    total-enrolled: uint,
    total-completed: uint,
    total-dropped: uint,
    completion-rate: uint,
    average-score: uint,
    last-calculated: uint
  }
)

;; Private Functions
(define-private (is-authorized)
  (or (is-eq tx-sender (var-get contract-admin))
      (default-to false (map-get? authorized-staff tx-sender))
      (default-to false (map-get? program-coordinators tx-sender))
  )
)

(define-private (is-admin-or-coordinator)
  (or (is-eq tx-sender (var-get contract-admin))
      (default-to false (map-get? program-coordinators tx-sender))
  )
)

(define-private (calculate-completion-rate (program-id uint))
  (let ((stats (default-to
    { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
    (map-get? program-statistics program-id)
  )))
    (if (> (get total-enrolled stats) u0)
      (/ (* (get total-completed stats) u100) (get total-enrolled stats))
      u0
    )
  )
)

(define-private (update-program-stats (program-id uint))
  (let (
    (current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    ))
    (completion-rate (calculate-completion-rate program-id))
  )
    (map-set program-statistics program-id {
      total-enrolled: (get total-enrolled current-stats),
      total-completed: (get total-completed current-stats),
      total-dropped: (get total-dropped current-stats),
      completion-rate: completion-rate,
      average-score: (get average-score current-stats),
      last-calculated: stacks-block-time
    })
    (ok true)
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

(define-public (add-program-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (map-set program-coordinators coordinator true)
    (print { action: "coordinator-authorized", coordinator: coordinator })
    (ok true)
  )
)

(define-public (remove-program-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
    (map-delete program-coordinators coordinator)
    (print { action: "coordinator-deauthorized", coordinator: coordinator })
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

;; Public Functions - Program Management
(define-public (register-program 
  (name (string-ascii 50))
  (description (string-ascii 200))
  (program-type (string-ascii 30))
  (duration-weeks uint)
  (max-participants uint)
  (token-reward-per-session uint)
  (milestone-rewards uint)
  (completion-bonus uint)
  (requirements (string-ascii 150))
  (start-date uint)
))
  (let ((program-id (var-get next-program-id)))
    (asserts! (is-admin-or-coordinator) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> duration-weeks u0) ERR-INVALID-PROGRAM-DATA)
    (asserts! (> max-participants u0) ERR-INVALID-PROGRAM-DATA)
    (asserts! (> token-reward-per-session u0) ERR-INVALID-PROGRAM-DATA)
    
    (map-set rehabilitation-programs program-id {
      name: name,
      description: description,
      program-type: program-type,
      duration-weeks: duration-weeks,
      max-participants: max-participants,
      current-participants: u0,
      token-reward-per-session: token-reward-per-session,
      milestone-rewards: milestone-rewards,
      completion-bonus: completion-bonus,
      requirements: requirements,
      status: "active",
      created-by: tx-sender,
      created-at: stacks-block-time,
      start-date: start-date,
      end-date: none
    })
    
    ;; Initialize program statistics
    (map-set program-statistics program-id {
      total-enrolled: u0,
      total-completed: u0,
      total-dropped: u0,
      completion-rate: u0,
      average-score: u0,
      last-calculated: stacks-block-time
    })
    
    (var-set next-program-id (+ program-id u1))
    (var-set total-programs (+ (var-get total-programs) u1))
    
    (print { action: "program-registered", program-id: program-id, name: name, created-by: tx-sender })
    (ok program-id)
  )
)

(define-public (update-program-status (program-id uint) (new-status (string-ascii 20)))
  (let ((program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND)))
    (asserts! (is-admin-or-coordinator) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    
    (map-set rehabilitation-programs program-id 
      (merge program { status: new-status })
    )
    
    (print { action: "program-status-updated", program-id: program-id, new-status: new-status })
    (ok true)
  )
)

;; Public Functions - Enrollment Management
(define-public (enroll-participant (user principal) (program-id uint))
  (let (
    (program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND))
    (enrollment-id (var-get next-enrollment-id))
    (existing-enrollment (map-get? user-program-enrollment { user: user, program-id: program-id }))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-none existing-enrollment) ERR-ALREADY-ENROLLED)
    (asserts! (is-eq (get status program) "active") ERR-PROGRAM-INACTIVE)
    (asserts! (< (get current-participants program) (get max-participants program)) ERR-PROGRAM-FULL)
    
    ;; Create enrollment record
    (map-set program-enrollments enrollment-id {
      user: user,
      program-id: program-id,
      enrollment-date: stacks-block-time,
      status: "active",
      sessions-completed: u0,
      milestones-achieved: u0,
      completion-date: none,
      dropout-date: none,
      dropout-reason: none,
      final-score: none
    })
    
    ;; Link user to enrollment
    (map-set user-program-enrollment { user: user, program-id: program-id } enrollment-id)
    
    ;; Update program participant count
    (map-set rehabilitation-programs program-id 
      (merge program { current-participants: (+ (get current-participants program) u1) })
    )
    
    ;; Initialize participant progress
    (map-set participant-progress { user: user, program-id: program-id } {
      attendance-rate: u100,
      behavior-score: u100,
      skill-assessments: u0,
      peer-evaluations: u0,
      staff-ratings: u100,
      last-updated: stacks-block-time
    })
    
    ;; Update statistics
    (let ((current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    )))
      (map-set program-statistics program-id 
        (merge current-stats { total-enrolled: (+ (get total-enrolled current-stats) u1) })
      )
    )
    
    (var-set next-enrollment-id (+ enrollment-id u1))
    (var-set total-enrollments (+ (var-get total-enrollments) u1))
    
    (print { action: "participant-enrolled", user: user, program-id: program-id, enrollment-id: enrollment-id })
    (ok enrollment-id)
  )
)

(define-public (complete-milestone (user principal) (program-id uint) (milestone-number uint))
  (let (
    (enrollment-id (unwrap! (map-get? user-program-enrollment { user: user, program-id: program-id }) ERR-NOT-ENROLLED))
    (enrollment (unwrap! (map-get? program-enrollments enrollment-id) ERR-PARTICIPANT-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq (get status enrollment) "active") ERR-INVALID-STATUS)
    
    ;; Update enrollment with milestone completion
    (map-set program-enrollments enrollment-id 
      (merge enrollment { 
        milestones-achieved: (+ (get milestones-achieved enrollment) u1)
      })
    )
    
    (print { action: "milestone-completed", user: user, program-id: program-id, milestone-number: milestone-number })
    (ok true)
  )
)

(define-public (graduate-participant (user principal) (program-id uint) (final-score uint))
  (let (
    (enrollment-id (unwrap! (map-get? user-program-enrollment { user: user, program-id: program-id }) ERR-NOT-ENROLLED))
    (enrollment (unwrap! (map-get? program-enrollments enrollment-id) ERR-PARTICIPANT-NOT-FOUND))
    (program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq (get status enrollment) "active") ERR-INVALID-STATUS)
    
    ;; Update enrollment with completion
    (map-set program-enrollments enrollment-id 
      (merge enrollment { 
        status: "completed",
        completion-date: (some stacks-block-time),
        final-score: (some final-score)
      })
    )
    
    ;; Update program participant count
    (map-set rehabilitation-programs program-id 
      (merge program { current-participants: (- (get current-participants program) u1) })
    )
    
    ;; Update statistics
    (let ((current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    )))
      (map-set program-statistics program-id 
        (merge current-stats { 
          total-completed: (+ (get total-completed current-stats) u1),
          average-score: (if (> (+ (get total-completed current-stats) u1) u0)
            (/ (+ (* (get average-score current-stats) (get total-completed current-stats)) final-score)
               (+ (get total-completed current-stats) u1))
            final-score
          )
        })
      )
    )
    
    (unwrap! (update-program-stats program-id) ERR-INVALID-STATUS)
    
    (print { action: "participant-graduated", user: user, program-id: program-id, final-score: final-score })
    (ok true)
  )
)

(define-public (drop-participant (user principal) (program-id uint) (reason (string-ascii 100)))
  (let (
    (enrollment-id (unwrap! (map-get? user-program-enrollment { user: user, program-id: program-id }) ERR-NOT-ENROLLED))
    (enrollment (unwrap! (map-get? program-enrollments enrollment-id) ERR-PARTICIPANT-NOT-FOUND))
    (program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq (get status enrollment) "active") ERR-INVALID-STATUS)
    
    ;; Update enrollment with dropout
    (map-set program-enrollments enrollment-id 
      (merge enrollment { 
        status: "dropped",
        dropout-date: (some stacks-block-time),
        dropout-reason: (some reason)
      })
    )
    
    ;; Update program participant count
    (map-set rehabilitation-programs program-id 
      (merge program { current-participants: (- (get current-participants program) u1) })
    )
    
    ;; Update statistics
    (let ((current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    )))
      (map-set program-statistics program-id 
        (merge current-stats { total-dropped: (+ (get total-dropped current-stats) u1) })
      )
    )
    
    (unwrap! (update-program-stats program-id) ERR-INVALID-STATUS)
    
    (print { action: "participant-dropped", user: user, program-id: program-id, reason: reason })
    (ok true)
  )
)

(define-public (update-participant-progress 
  (user principal) 
  (program-id uint) 
  (attendance-rate uint)
  (behavior-score uint)
  (skill-assessments uint)
  (staff-ratings uint)
))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-some (map-get? user-program-enrollment { user: user, program-id: program-id })) ERR-NOT-ENROLLED)
    
    (map-set participant-progress { user: user, program-id: program-id } {
      attendance-rate: attendance-rate,
      behavior-score: behavior-score,
      skill-assessments: skill-assessments,
      peer-evaluations: u0,
      staff-ratings: staff-ratings,
      last-updated: stacks-block-time
    })
    
    (print { action: "progress-updated", user: user, program-id: program-id })
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-program-info (program-id uint))
  (map-get? rehabilitation-programs program-id)
)

(define-read-only (get-participant-enrollment (user principal) (program-id uint))
  (match (map-get? user-program-enrollment { user: user, program-id: program-id })
    enrollment-id (map-get? program-enrollments enrollment-id)
    none
  )
)

(define-read-only (get-participant-progress (user principal) (program-id uint))
  (map-get? participant-progress { user: user, program-id: program-id })
)

(define-read-only (get-program-statistics (program-id uint))
  (map-get? program-statistics program-id)
)

(define-read-only (get-completion-rate (program-id uint))
  (calculate-completion-rate program-id)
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

(define-read-only (is-program-coordinator (coordinator principal))
  (default-to false (map-get? program-coordinators coordinator))
)

(define-read-only (get-total-programs)
  (var-get total-programs)
)

(define-read-only (get-total-enrollments)
  (var-get total-enrollments)
)

(define-read-only (get-enrollment-status (user principal) (program-id uint))
  (match (map-get? user-program-enrollment { user: user, program-id: program-id })
    enrollment-id (match (map-get? program-enrollments enrollment-id)
      enrollment (some (get status enrollment))
      none
    )
    none
  )
)

;; Initialize contract
(begin
  (print { action: "program-registry-deployed", deployer: CONTRACT-OWNER, timestamp: stacks-block-time })
)
  (let (
    (enrollment-id (unwrap! (map-get? user-program-enrollment { user: user, program-id: program-id }) ERR-NOT-ENROLLED))
    (enrollment (unwrap! (map-get? program-enrollments enrollment-id) ERR-PARTICIPANT-NOT-FOUND))
    (program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq (get status enrollment) "active") ERR-INVALID-STATUS)
    
    ;; Update enrollment with completion
    (map-set program-enrollments enrollment-id 
      (merge enrollment { 
        status: "completed",
        completion-date: (some stacks-block-time),
        final-score: (some final-score)
      })
    )
    
    ;; Update program participant count
    (map-set rehabilitation-programs program-id 
      (merge program { current-participants: (- (get current-participants program) u1) })
    )
    
    ;; Update statistics
    (let ((current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    )))
      (map-set program-statistics program-id 
        (merge current-stats { 
          total-completed: (+ (get total-completed current-stats) u1),
          average-score: (if (> (+ (get total-completed current-stats) u1) u0)
            (/ (+ (* (get average-score current-stats) (get total-completed current-stats)) final-score)
               (+ (get total-completed current-stats) u1))
            final-score
          )
        })
      )
    )
    
    (unwrap! (update-program-stats program-id) ERR-INVALID-STATUS)
    
    (print { action: "participant-graduated", user: user, program-id: program-id, final-score: final-score })
    (ok true)
  )
)

(define-public (drop-participant (user principal) (program-id uint) (reason (string-ascii 100)))
  (let (
    (enrollment-id (unwrap! (map-get? user-program-enrollment { user: user, program-id: program-id }) ERR-NOT-ENROLLED))
    (enrollment (unwrap! (map-get? program-enrollments enrollment-id) ERR-PARTICIPANT-NOT-FOUND))
    (program (unwrap! (map-get? rehabilitation-programs program-id) ERR-PROGRAM-NOT-FOUND))
  )
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq (get status enrollment) "active") ERR-INVALID-STATUS)
    
    ;; Update enrollment with dropout
    (map-set program-enrollments enrollment-id 
      (merge enrollment { 
        status: "dropped",
        dropout-date: (some stacks-block-time),
        dropout-reason: (some reason)
      })
    )
    
    ;; Update program participant count
    (map-set rehabilitation-programs program-id 
      (merge program { current-participants: (- (get current-participants program) u1) })
    )
    
    ;; Update statistics
    (let ((current-stats (default-to
      { total-enrolled: u0, total-completed: u0, total-dropped: u0, completion-rate: u0, average-score: u0, last-calculated: u0 }
      (map-get? program-statistics program-id)
    )))
      (map-set program-statistics program-id 
        (merge current-stats { total-dropped: (+ (get total-dropped current-stats) u1) })
      )
    )
    
    (unwrap! (update-program-stats program-id) ERR-INVALID-STATUS)
    
    (print { action: "participant-dropped", user: user, program-id: program-id, reason: reason })
    (ok true)
  )
)

(define-public (update-participant-progress 
  (user principal) 
  (program-id uint) 
  (attendance-rate uint)
  (behavior-score uint)
  (skill-assessments uint)
  (staff-ratings uint)
))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get is-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-some (map-get? user-program-enrollment { user: user, program-id: program-id })) ERR-NOT-ENROLLED)
    
    (map-set participant-progress { user: user, program-id: program-id } {
      attendance-rate: attendance-rate,
      behavior-score: behavior-score,
      skill-assessments: skill-assessments,
      peer-evaluations: u0,
      staff-ratings: staff-ratings,
      last-updated: stacks-block-time
    })
    
    (print { action: "progress-updated", user: user, program-id: program-id })
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-program-info (program-id uint))
  (map-get? rehabilitation-programs program-id)
)

(define-read-only (get-participant-enrollment (user principal) (program-id uint))
  (match (map-get? user-program-enrollment { user: user, program-id: program-id })
    enrollment-id (map-get? program-enrollments enrollment-id)
    none
  )
)

(define-read-only (get-participant-progress (user principal) (program-id uint))
  (map-get? participant-progress { user: user, program-id: program-id })
)

(define-read-only (get-program-statistics (program-id uint))
  (map-get? program-statistics program-id)
)

(define-read-only (get-completion-rate (program-id uint))
  (calculate-completion-rate program-id)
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

(define-read-only (is-program-coordinator (coordinator principal))
  (default-to false (map-get? program-coordinators coordinator))
)

(define-read-only (get-total-programs)
  (var-get total-programs)
)

(define-read-only (get-total-enrollments)
  (var-get total-enrollments)
)

(define-read-only (get-enrollment-status (user principal) (program-id uint))
  (match (map-get? user-program-enrollment { user: user, program-id: program-id })
    enrollment-id (match (map-get? program-enrollments enrollment-id)
      enrollment (some (get status enrollment))
      none
    )
    none
  )
)

;; Initialize contract
(begin
  (print { action: "program-registry-deployed", deployer: CONTRACT-OWNER, timestamp: stacks-block-time })
)


