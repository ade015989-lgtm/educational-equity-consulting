(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))

(define-map district-initiatives
  { district: principal }
  {
    district-name: (string-ascii 100),
    achievement-gap-baseline: uint,
    resource-allocation-score: uint,
    professional-development-hours: uint,
    initiated-at: uint
  }
)

(define-map outcome-measurements
  { district: principal, measurement-period: uint }
  {
    achievement-gap-current: uint,
    student-growth-percentile: uint,
    equity-index: uint,
    measured-at: uint
  }
)

(define-map professional-development
  { district: principal, session-id: uint }
  {
    training-topic: (string-ascii 200),
    participants-count: uint,
    completion-rate: uint,
    session-date: uint
  }
)

(define-public (register-district-initiative (district principal) (name (string-ascii 100)) (gap-baseline uint) (allocation-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? district-initiatives { district: district })) err-already-exists)
    (ok (map-set district-initiatives
      { district: district }
      {
        district-name: name,
        achievement-gap-baseline: gap-baseline,
        resource-allocation-score: allocation-score,
        professional-development-hours: u0,
        initiated-at: stacks-block-height
      }
    ))
  )
)

(define-public (record-outcome-measurement (district principal) (period uint) (current-gap uint) (growth-percentile uint) (equity-idx uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set outcome-measurements
      { district: district, measurement-period: period }
      {
        achievement-gap-current: current-gap,
        student-growth-percentile: growth-percentile,
        equity-index: equity-idx,
        measured-at: stacks-block-height
      }
    ))
  )
)

(define-public (log-professional-development (district principal) (session-id uint) (topic (string-ascii 200)) (participants uint) (completion uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set professional-development
      { district: district, session-id: session-id }
      {
        training-topic: topic,
        participants-count: participants,
        completion-rate: completion,
        session-date: stacks-block-height
      }
    ))
  )
)

(define-public (update-pd-hours (district principal) (additional-hours uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? district-initiatives { district: district })
      initiative (ok (map-set district-initiatives
        { district: district }
        (merge initiative { professional-development-hours: (+ (get professional-development-hours initiative) additional-hours) })
      ))
      err-not-found
    )
  )
)

(define-read-only (get-district-initiative (district principal))
  (map-get? district-initiatives { district: district })
)

(define-read-only (get-outcome-measurement (district principal) (period uint))
  (map-get? outcome-measurements { district: district, measurement-period: period })
)

(define-read-only (get-pd-session (district principal) (session-id uint))
  (map-get? professional-development { district: district, session-id: session-id })
)
