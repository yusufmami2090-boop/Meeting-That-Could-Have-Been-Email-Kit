;; agenda-vacuum-detector.clar
;; Flags meetings whose goal is to decide the goal
;; Detects and tracks meetings lacking clear purpose or actionable objectives

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-clarity-score (err u103))
(define-constant err-unauthorized (err u104))

;; Clarity score thresholds
(define-constant clarity-threshold u50)
(define-constant high-clarity u80)
(define-constant low-clarity u30)

;; Data variables
(define-data-var meeting-counter uint u0)
(define-data-var total-flagged-meetings uint u0)
(define-data-var total-clarity-score uint u0)

;; Meeting data structure
(define-map meetings
  { meeting-id: uint }
  {
    organizer: principal,
    title: (string-ascii 100),
    agenda: (string-ascii 500),
    clarity-score: uint,
    is-flagged: bool,
    participants-count: uint,
    duration-minutes: uint,
    timestamp: uint,
    has-clear-objectives: bool,
    has-action-items: bool
  }
)

;; Organizer statistics
(define-map organizer-stats
  { organizer: principal }
  {
    total-meetings: uint,
    flagged-meetings: uint,
    average-clarity-score: uint,
    last-meeting-id: uint
  }
)

;; Meeting flags and reasons
(define-map meeting-flags
  { meeting-id: uint }
  {
    flag-reason: (string-ascii 200),
    flagged-by: principal,
    flag-timestamp: uint,
    severity: uint
  }
)

;; Read-only functions

(define-read-only (get-meeting (meeting-id uint))
  (ok (map-get? meetings { meeting-id: meeting-id }))
)

(define-read-only (get-meeting-counter)
  (ok (var-get meeting-counter))
)

(define-read-only (get-total-flagged-meetings)
  (ok (var-get total-flagged-meetings))
)

(define-read-only (get-organizer-stats (organizer principal))
  (ok (map-get? organizer-stats { organizer: organizer }))
)

(define-read-only (get-meeting-flag (meeting-id uint))
  (ok (map-get? meeting-flags { meeting-id: meeting-id }))
)

(define-read-only (is-meeting-flagged (meeting-id uint))
  (ok (match (map-get? meetings { meeting-id: meeting-id })
    meeting (get is-flagged meeting)
    false
  ))
)

(define-read-only (calculate-average-clarity)
  (let (
    (total-meetings (var-get meeting-counter))
    (total-score (var-get total-clarity-score))
  )
    (if (> total-meetings u0)
      (ok (/ total-score total-meetings))
      (ok u0)
    )
  )
)

(define-read-only (get-clarity-status (clarity-score uint))
  (if (>= clarity-score high-clarity)
    (ok "High Clarity")
    (if (>= clarity-score clarity-threshold)
      (ok "Moderate Clarity")
      (ok "Low Clarity - Flagged")
    )
  )
)

;; Private functions

(define-private (should-flag-meeting (clarity-score uint) (has-objectives bool) (has-actions bool))
  (or
    (< clarity-score clarity-threshold)
    (and (not has-objectives) (not has-actions))
  )
)

(define-private (calculate-severity (clarity-score uint))
  (if (< clarity-score low-clarity)
    u3  ;; High severity
    (if (< clarity-score clarity-threshold)
      u2  ;; Medium severity
      u1  ;; Low severity
    )
  )
)

(define-private (update-organizer-stats-internal (organizer principal) (meeting-id uint) (clarity-score uint) (is-flagged bool))
  (let (
    (current-stats (default-to
      { total-meetings: u0, flagged-meetings: u0, average-clarity-score: u0, last-meeting-id: u0 }
      (map-get? organizer-stats { organizer: organizer })
    ))
    (new-total (+ (get total-meetings current-stats) u1))
    (new-flagged (if is-flagged (+ (get flagged-meetings current-stats) u1) (get flagged-meetings current-stats)))
    (total-score (+ (* (get average-clarity-score current-stats) (get total-meetings current-stats)) clarity-score))
    (new-average (/ total-score new-total))
  )
    (map-set organizer-stats
      { organizer: organizer }
      {
        total-meetings: new-total,
        flagged-meetings: new-flagged,
        average-clarity-score: new-average,
        last-meeting-id: meeting-id
      }
    )
    true
  )
)

;; Public functions

(define-public (register-meeting
  (title (string-ascii 100))
  (agenda (string-ascii 500))
  (clarity-score uint)
  (participants-count uint)
  (duration-minutes uint)
  (has-clear-objectives bool)
  (has-action-items bool)
)
  (let (
    (meeting-id (+ (var-get meeting-counter) u1))
    (is-flagged (should-flag-meeting clarity-score has-clear-objectives has-action-items))
    (severity (calculate-severity clarity-score))
  )
    (asserts! (<= clarity-score u100) err-invalid-clarity-score)
    (asserts! (is-none (map-get? meetings { meeting-id: meeting-id })) err-already-exists)
    
    ;; Store meeting data
    (map-set meetings
      { meeting-id: meeting-id }
      {
        organizer: tx-sender,
        title: title,
        agenda: agenda,
        clarity-score: clarity-score,
        is-flagged: is-flagged,
        participants-count: participants-count,
        duration-minutes: duration-minutes,
        timestamp: stacks-block-height,
        has-clear-objectives: has-clear-objectives,
        has-action-items: has-action-items
      }
    )
    
    ;; Store flag information if meeting is flagged
    (if is-flagged
      (begin
        (map-set meeting-flags
          { meeting-id: meeting-id }
          {
            flag-reason: "Meeting lacks clear objectives or has low clarity score",
            flagged-by: tx-sender,
            flag-timestamp: stacks-block-height,
            severity: severity
          }
        )
        (var-set total-flagged-meetings (+ (var-get total-flagged-meetings) u1))
      )
      true
    )
    
    ;; Update counters and stats
    (var-set meeting-counter meeting-id)
    (var-set total-clarity-score (+ (var-get total-clarity-score) clarity-score))
    (update-organizer-stats-internal tx-sender meeting-id clarity-score is-flagged)
    
    (ok meeting-id)
  )
)

(define-public (update-meeting-clarity
  (meeting-id uint)
  (new-clarity-score uint)
  (has-clear-objectives bool)
  (has-action-items bool)
)
  (let (
    (meeting (unwrap! (map-get? meetings { meeting-id: meeting-id }) err-not-found))
    (is-flagged (should-flag-meeting new-clarity-score has-clear-objectives has-action-items))
    (old-score (get clarity-score meeting))
  )
    (asserts! (is-eq tx-sender (get organizer meeting)) err-unauthorized)
    (asserts! (<= new-clarity-score u100) err-invalid-clarity-score)
    
    ;; Update meeting
    (map-set meetings
      { meeting-id: meeting-id }
      (merge meeting {
        clarity-score: new-clarity-score,
        is-flagged: is-flagged,
        has-clear-objectives: has-clear-objectives,
        has-action-items: has-action-items
      })
    )
    
    ;; Update total clarity score
    (var-set total-clarity-score
      (+ (- (var-get total-clarity-score) old-score) new-clarity-score)
    )
    
    ;; Update flag count if status changed
    (if (and is-flagged (not (get is-flagged meeting)))
      (var-set total-flagged-meetings (+ (var-get total-flagged-meetings) u1))
      (if (and (not is-flagged) (get is-flagged meeting))
        (var-set total-flagged-meetings (- (var-get total-flagged-meetings) u1))
        true
      )
    )
    
    (ok true)
  )
)

(define-public (flag-meeting-manually
  (meeting-id uint)
  (reason (string-ascii 200))
  (severity uint)
)
  (let (
    (meeting (unwrap! (map-get? meetings { meeting-id: meeting-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get organizer meeting)) err-unauthorized)
    (asserts! (<= severity u3) err-invalid-clarity-score)
    
    ;; Update meeting flag status
    (map-set meetings
      { meeting-id: meeting-id }
      (merge meeting { is-flagged: true })
    )
    
    ;; Store flag information
    (map-set meeting-flags
      { meeting-id: meeting-id }
      {
        flag-reason: reason,
        flagged-by: tx-sender,
        flag-timestamp: stacks-block-height,
        severity: severity
      }
    )
    
    ;; Update flagged count if not already flagged
    (if (not (get is-flagged meeting))
      (var-set total-flagged-meetings (+ (var-get total-flagged-meetings) u1))
      true
    )
    
    (ok true)
  )
)

