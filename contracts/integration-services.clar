;; Integration Services Contract
;; Manages community support, integration programs, and progress monitoring

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PROGRAM-NOT-FOUND (err u501))
(define-constant ERR-PARTICIPANT-NOT-FOUND (err u502))
(define-constant ERR-INVALID-INPUT (err u503))
(define-constant ERR-ALREADY-ENROLLED (err u504))
(define-constant ERR-PROGRAM-FULL (err u505))
(define-constant ERR-RESOURCE-NOT-AVAILABLE (err u506))
(define-constant ERR-INVALID-STATUS (err u507))

;; Program Type Constants
(define-constant PROGRAM-LANGUAGE u1)
(define-constant PROGRAM-CULTURAL-ORIENTATION u2)
(define-constant PROGRAM-JOB-TRAINING u3)
(define-constant PROGRAM-EDUCATION u4)
(define-constant PROGRAM-HEALTHCARE-ACCESS u5)
(define-constant PROGRAM-HOUSING-ASSISTANCE u6)
(define-constant PROGRAM-LEGAL-ORIENTATION u7)
(define-constant PROGRAM-COMMUNITY-ENGAGEMENT u8)
(define-constant PROGRAM-MENTAL-HEALTH u9)

;; Participant Status Constants
(define-constant STATUS-ENROLLED u1)
(define-constant STATUS-ACTIVE u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-WITHDRAWN u4)
(define-constant STATUS-SUSPENDED u5)

;; Progress Level Constants
(define-constant PROGRESS-BEGINNER u1)
(define-constant PROGRESS-INTERMEDIATE u2)
(define-constant PROGRESS-ADVANCED u3)
(define-constant PROGRESS-PROFICIENT u4)

;; Data Variables
(define-data-var next-program-id uint u1)
(define-data-var next-enrollment-id uint u1)
(define-data-var next-resource-id uint u1)
(define-data-var total-programs uint u0)
(define-data-var active-participants uint u0)

;; Data Maps
(define-map integration-programs
  { program-id: uint }
  {
    program-name: (string-ascii 100),
    program-type: uint,
    description: (string-ascii 500),
    provider-id: uint,
    coordinator: principal,
    max-participants: uint,
    current-participants: uint,
    duration-weeks: uint,
    start-date: uint,
    end-date: (optional uint),
    location: (string-ascii 200),
    schedule: (string-ascii 300),
    prerequisites: (string-ascii 300),
    learning-objectives: (string-ascii 500),
    completion-criteria: (string-ascii 400),
    certification-offered: bool,
    cost-per-participant: uint,
    funding-source: (optional uint),
    status: uint,
    created-date: uint,
    last-updated: uint
  }
)

(define-map program-enrollments
  { enrollment-id: uint }
  {
    program-id: uint,
    case-id: uint,
    participant-name: (string-ascii 100),
    enrollment-date: uint,
    start-date: (optional uint),
    completion-date: (optional uint),
    status: uint,
    progress-level: uint,
    attendance-rate: uint,
    performance-score: uint,
    enrolled-by: principal,
    notes: (string-ascii 500),
    goals: (string-ascii 400),
    barriers: (string-ascii 400),
    support-needed: (string-ascii 300)
  }
)

(define-map community-resources
  { resource-id: uint }
  {
    resource-name: (string-ascii 100),
    resource-type: (string-ascii 50),
    description: (string-ascii 400),
    provider-organization: (string-ascii 100),
    contact-info: (string-ascii 200),
    location: (string-ascii 200),
    availability: (string-ascii 200),
    capacity: uint,
    current-usage: uint,
    cost: uint,
    eligibility-criteria: (string-ascii 300),
    languages-supported: (string-ascii 100),
    accessibility-features: (string-ascii 200),
    created-date: uint,
    last-updated: uint,
    verified: bool,
    verified-by: (optional principal)
  }
)

(define-map progress-assessments
  { enrollment-id: uint, assessment-id: uint }
  {
    assessment-date: uint,
    assessor: principal,
    progress-level: uint,
    skills-acquired: (string-ascii 500),
    areas-for-improvement: (string-ascii 400),
    goals-achieved: (string-ascii 400),
    next-steps: (string-ascii 300),
    overall-score: uint,
    attendance-rate: uint,
    participation-quality: uint,
    recommendations: (string-ascii 400)
  }
)

(define-map assessment-count
  { enrollment-id: uint }
  { count: uint }
)

(define-map community-feedback
  { feedback-id: uint }
  {
    program-id: (optional uint),
    resource-id: (optional uint),
    feedback-type: (string-ascii 50),
    rating: uint,
    comments: (string-ascii 500),
    submitted-by: principal,
    submission-date: uint,
    case-id: (optional uint),
    anonymous: bool,
    follow-up-required: bool,
    response: (optional (string-ascii 400)),
    responded-by: (optional principal),
    response-date: (optional uint)
  }
)

(define-map integration-outcomes
  { case-id: uint }
  {
    employment-status: (string-ascii 50),
    education-level: (string-ascii 50),
    language-proficiency: uint,
    housing-stability: uint,
    healthcare-access: uint,
    community-connections: uint,
    legal-status-progress: uint,
    overall-integration-score: uint,
    self-sufficiency-level: uint,
    cultural-adaptation: uint,
    last-assessment-date: uint,
    assessed-by: principal,
    goals-for-next-period: (string-ascii 400),
    support-services-needed: (string-ascii 300)
  }
)

(define-map service-coordination
  { coordination-id: uint }
  {
    case-id: uint,
    services-involved: (list 5 uint),
    coordinator: principal,
    coordination-date: uint,
    meeting-notes: (string-ascii 500),
    action-items: (string-ascii 500),
    next-meeting: (optional uint),
    participants: (list 5 principal),
    outcomes: (string-ascii 400),
    follow-up-required: bool
  }
)

(define-map authorized-coordinators
  { coordinator: principal }
  {
    authorized: bool,
    role: (string-ascii 50),
    programs-managed: (list 10 uint),
    specializations: (string-ascii 200)
  }
)

;; Data Variables for IDs
(define-data-var next-feedback-id uint u1)
(define-data-var next-coordination-id uint u1)

;; Authorization Functions
(define-public (authorize-coordinator
  (coordinator principal)
  (role (string-ascii 50))
  (specializations (string-ascii 200))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-coordinators
      { coordinator: coordinator }
      {
        authorized: true,
        role: role,
        programs-managed: (list),
        specializations: specializations
      }
    ))
  )
)

(define-public (revoke-coordinator (coordinator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-coordinators
      { coordinator: coordinator }
      {
        authorized: false,
        role: "",
        programs-managed: (list),
        specializations: ""
      }
    ))
  )
)

(define-read-only (is-authorized-coordinator (coordinator principal))
  (default-to false (get authorized (map-get? authorized-coordinators { coordinator: coordinator })))
)

;; Program Management Functions
(define-public (create-integration-program
  (program-name (string-ascii 100))
  (program-type uint)
  (description (string-ascii 500))
  (provider-id uint)
  (max-participants uint)
  (duration-weeks uint)
  (start-date uint)
  (location (string-ascii 200))
  (schedule (string-ascii 300))
  (prerequisites (string-ascii 300))
  (learning-objectives (string-ascii 500))
  (completion-criteria (string-ascii 400))
  (certification-offered bool)
  (cost-per-participant uint)
)
  (let
    (
      (program-id (var-get next-program-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len program-name) u0) ERR-INVALID-INPUT)
    (asserts! (and (>= program-type u1) (<= program-type u9)) ERR-INVALID-INPUT)
    (asserts! (> max-participants u0) ERR-INVALID-INPUT)
    (asserts! (> duration-weeks u0) ERR-INVALID-INPUT)

    ;; Create the program
    (map-set integration-programs
      { program-id: program-id }
      {
        program-name: program-name,
        program-type: program-type,
        description: description,
        provider-id: provider-id,
        coordinator: tx-sender,
        max-participants: max-participants,
        current-participants: u0,
        duration-weeks: duration-weeks,
        start-date: start-date,
        end-date: none,
        location: location,
        schedule: schedule,
        prerequisites: prerequisites,
        learning-objectives: learning-objectives,
        completion-criteria: completion-criteria,
        certification-offered: certification-offered,
        cost-per-participant: cost-per-participant,
        funding-source: none,
        status: STATUS-ACTIVE,
        created-date: current-time,
        last-updated: current-time
      }
    )

    (var-set next-program-id (+ program-id u1))
    (var-set total-programs (+ (var-get total-programs) u1))

    (ok program-id)
  )
)

(define-public (enroll-participant
  (program-id uint)
  (case-id uint)
  (participant-name (string-ascii 100))
  (goals (string-ascii 400))
  (barriers (string-ascii 400))
  (support-needed (string-ascii 300))
)
  (let
    (
      (program-data (unwrap! (map-get? integration-programs { program-id: program-id }) ERR-PROGRAM-NOT-FOUND))
      (enrollment-id (var-get next-enrollment-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (< (get current-participants program-data) (get max-participants program-data)) ERR-PROGRAM-FULL)
    (asserts! (> case-id u0) ERR-INVALID-INPUT)
    (asserts! (> (len participant-name) u0) ERR-INVALID-INPUT)

    ;; Create enrollment
    (map-set program-enrollments
      { enrollment-id: enrollment-id }
      {
        program-id: program-id,
        case-id: case-id,
        participant-name: participant-name,
        enrollment-date: current-time,
        start-date: none,
        completion-date: none,
        status: STATUS-ENROLLED,
        progress-level: PROGRESS-BEGINNER,
        attendance-rate: u0,
        performance-score: u0,
        enrolled-by: tx-sender,
        notes: "",
        goals: goals,
        barriers: barriers,
        support-needed: support-needed
      }
    )

    ;; Update program participant count
    (map-set integration-programs
      { program-id: program-id }
      (merge program-data {
        current-participants: (+ (get current-participants program-data) u1),
        last-updated: current-time
      })
    )

    ;; Initialize assessment count
    (map-set assessment-count { enrollment-id: enrollment-id } { count: u0 })

    (var-set next-enrollment-id (+ enrollment-id u1))
    (var-set active-participants (+ (var-get active-participants) u1))

    (ok enrollment-id)
  )
)

(define-public (update-participant-progress
  (enrollment-id uint)
  (new-progress-level uint)
  (attendance-rate uint)
  (performance-score uint)
  (notes (string-ascii 500))
)
  (let
    (
      (enrollment-data (unwrap! (map-get? program-enrollments { enrollment-id: enrollment-id }) ERR-PARTICIPANT-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-progress-level u1) (<= new-progress-level u4)) ERR-INVALID-INPUT)
    (asserts! (<= attendance-rate u100) ERR-INVALID-INPUT)
    (asserts! (<= performance-score u100) ERR-INVALID-INPUT)

    ;; Update enrollment
    (map-set program-enrollments
      { enrollment-id: enrollment-id }
      (merge enrollment-data {
        progress-level: new-progress-level,
        attendance-rate: attendance-rate,
        performance-score: performance-score,
        notes: notes
      })
    )

    (ok true)
  )
)

;; Community Resource Management
(define-public (add-community-resource
  (resource-name (string-ascii 100))
  (resource-type (string-ascii 50))
  (description (string-ascii 400))
  (provider-organization (string-ascii 100))
  (contact-info (string-ascii 200))
  (location (string-ascii 200))
  (availability (string-ascii 200))
  (capacity uint)
  (cost uint)
  (eligibility-criteria (string-ascii 300))
  (languages-supported (string-ascii 100))
  (accessibility-features (string-ascii 200))
)
  (let
    (
      (resource-id (var-get next-resource-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len resource-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len resource-type) u0) ERR-INVALID-INPUT)

    ;; Add resource
    (map-set community-resources
      { resource-id: resource-id }
      {
        resource-name: resource-name,
        resource-type: resource-type,
        description: description,
        provider-organization: provider-organization,
        contact-info: contact-info,
        location: location,
        availability: availability,
        capacity: capacity,
        current-usage: u0,
        cost: cost,
        eligibility-criteria: eligibility-criteria,
        languages-supported: languages-supported,
        accessibility-features: accessibility-features,
        created-date: current-time,
        last-updated: current-time,
        verified: false,
        verified-by: none
      }
    )

    (var-set next-resource-id (+ resource-id u1))

    (ok resource-id)
  )
)

;; Progress Assessment Functions
(define-public (conduct-progress-assessment
  (enrollment-id uint)
  (progress-level uint)
  (skills-acquired (string-ascii 500))
  (areas-for-improvement (string-ascii 400))
  (goals-achieved (string-ascii 400))
  (next-steps (string-ascii 300))
  (overall-score uint)
  (attendance-rate uint)
  (participation-quality uint)
  (recommendations (string-ascii 400))
)
  (let
    (
      (enrollment-data (unwrap! (map-get? program-enrollments { enrollment-id: enrollment-id }) ERR-PARTICIPANT-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (assessment-count-data (default-to u0 (get count (map-get? assessment-count { enrollment-id: enrollment-id }))))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= progress-level u1) (<= progress-level u4)) ERR-INVALID-INPUT)
    (asserts! (<= overall-score u100) ERR-INVALID-INPUT)
    (asserts! (<= attendance-rate u100) ERR-INVALID-INPUT)
    (asserts! (<= participation-quality u100) ERR-INVALID-INPUT)

    ;; Record assessment
    (map-set progress-assessments
      { enrollment-id: enrollment-id, assessment-id: (+ assessment-count-data u1) }
      {
        assessment-date: current-time,
        assessor: tx-sender,
        progress-level: progress-level,
        skills-acquired: skills-acquired,
        areas-for-improvement: areas-for-improvement,
        goals-achieved: goals-achieved,
        next-steps: next-steps,
        overall-score: overall-score,
        attendance-rate: attendance-rate,
        participation-quality: participation-quality,
        recommendations: recommendations
      }
    )

    ;; Update assessment count
    (map-set assessment-count { enrollment-id: enrollment-id } { count: (+ assessment-count-data u1) })

    ;; Update enrollment progress
    (unwrap-panic (update-participant-progress enrollment-id progress-level attendance-rate overall-score "Assessment completed"))

    (ok true)
  )
)

;; Integration Outcome Tracking
(define-public (record-integration-outcomes
  (case-id uint)
  (employment-status (string-ascii 50))
  (education-level (string-ascii 50))
  (language-proficiency uint)
  (housing-stability uint)
  (healthcare-access uint)
  (community-connections uint)
  (legal-status-progress uint)
  (self-sufficiency-level uint)
  (cultural-adaptation uint)
  (goals-for-next-period (string-ascii 400))
  (support-services-needed (string-ascii 300))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (overall-score (/ (+ language-proficiency housing-stability healthcare-access community-connections legal-status-progress self-sufficiency-level cultural-adaptation) u7))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-authorized-coordinator tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> case-id u0) ERR-INVALID-INPUT)
    (asserts! (<= language-proficiency u100) ERR-INVALID-INPUT)
    (asserts! (<= housing-stability u100) ERR-INVALID-INPUT)
    (asserts! (<= healthcare-access u100) ERR-INVALID-INPUT)
    (asserts! (<= community-connections u100) ERR-INVALID-INPUT)
    (asserts! (<= legal-status-progress u100) ERR-INVALID-INPUT)
    (asserts! (<= self-sufficiency-level u100) ERR-INVALID-INPUT)
    (asserts! (<= cultural-adaptation u100) ERR-INVALID-INPUT)

    ;; Record outcomes
    (map-set integration-outcomes
      { case-id: case-id }
      {
        employment-status: employment-status,
        education-level: education-level,
        language-proficiency: language-proficiency,
        housing-stability: housing-stability,
        healthcare-access: healthcare-access,
        community-connections: community-connections,
        legal-status-progress: legal-status-progress,
        overall-integration-score: overall-score,
        self-sufficiency-level: self-sufficiency-level,
        cultural-adaptation: cultural-adaptation,
        last-assessment-date: current-time,
        assessed-by: tx-sender,
        goals-for-next-period: goals-for-next-period,
        support-services-needed: support-services-needed
      }
    )

    (ok true)
  )
)

;; Community Feedback Functions
(define-public (submit-feedback
  (program-id (optional uint))
  (resource-id (optional uint))
  (feedback-type (string-ascii 50))
  (rating uint)
  (comments (string-ascii 500))
  (case-id (optional uint))
  (anonymous bool)
  (follow-up-required bool)
)
  (let
    (
      (feedback-id (var-get next-feedback-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-INPUT)
    (asserts! (> (len feedback-type) u0) ERR-INVALID-INPUT)

    ;; Submit feedback
    (map-set community-feedback
      { feedback-id: feedback-id }
      {
        program-id: program-id,
        resource-id: resource-id,
        feedback-type: feedback-type,
        rating: rating,
        comments: comments,
        submitted-by: tx-sender,
        submission-date: current-time,
        case-id: case-id,
        anonymous: anonymous,
        follow-up-required: follow-up-required,
        response: none,
        responded-by: none,
        response-date: none
      }
    )

    (var-set next-feedback-id (+ feedback-id u1))

    (ok feedback-id)
  )
)

;; Read-only Functions
(define-read-only (get-integration-program (program-id uint))
  (map-get? integration-programs { program-id: program-id })
)

(define-read-only (get-program-enrollment (enrollment-id uint))
  (map-get? program-enrollments { enrollment-id: enrollment-id })
)

(define-read-only (get-community-resource (resource-id uint))
  (map-get? community-resources { resource-id: resource-id })
)

(define-read-only (get-progress-assessment (enrollment-id uint) (assessment-id uint))
  (map-get? progress-assessments { enrollment-id: enrollment-id, assessment-id: assessment-id })
)

(define-read-only (get-integration-outcomes (case-id uint))
  (map-get? integration-outcomes { case-id: case-id })
)

(define-read-only (get-community-feedback (feedback-id uint))
  (map-get? community-feedback { feedback-id: feedback-id })
)

(define-read-only (get-total-programs)
  (var-get total-programs)
)

(define-read-only (get-active-participants)
  (var-get active-participants)
)

(define-read-only (get-programs-by-type (program-type uint))
  ;; This would require iteration in a real implementation
  ;; For now, return a placeholder
  (list)
)

(define-read-only (get-available-programs)
  ;; This would require iteration in a real implementation
  ;; For now, return a placeholder
  (list)
)

(define-read-only (get-participant-enrollments (case-id uint))
  ;; This would require iteration in a real implementation
  ;; For now, return a placeholder
  (list)
)
