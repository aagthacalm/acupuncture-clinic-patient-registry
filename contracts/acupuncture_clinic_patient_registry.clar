;; title: acupuncture_clinic_patient_registry
;; version: 1.0.0
;; summary: Smart contract for Acupuncture Clinic Patient Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant CLINIC-OWNER tx-sender)

(define-data-var total-patients uint u0)
(define-data-var clinic-name (string-ascii 100) "Harmony Acupuncture Clinic")

(define-map patients
  { patient-id: uint }
  {
    name: (string-ascii 50),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    age: uint,
    condition: (string-ascii 200),
    registered-at: uint,
    active: bool
  }
)

(define-map patient-visits
  { patient-id: uint, visit-number: uint }
  {
    visit-date: uint,
    notes: (string-ascii 500),
    treatment-type: (string-ascii 50)
  }
)

(define-map patient-counter
  { patient-id: uint }
  { total-visits: uint }
)

(define-read-only (get-total-patients)
  (var-get total-patients)
)

(define-read-only (get-patient-info (patient-id uint))
  (map-get? patients { patient-id: patient-id })
)

(define-read-only (get-patient-visits (patient-id uint))
  (map-get? patient-counter { patient-id: patient-id })
)

(define-public (register-patient
  (name (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (age uint)
  (condition (string-ascii 200))
)
  (let
    (
      (patient-id (+ (var-get total-patients) u1))
    )
    (if (> (len name) u0)
      (begin
        (map-set patients
          { patient-id: patient-id }
          {
            name: name,
            email: email,
            phone: phone,
            age: age,
            condition: condition,
            registered-at: burn-block-height,
            active: true
          }
        )
        (map-set patient-counter
          { patient-id: patient-id }
          { total-visits: u0 }
        )
        (var-set total-patients patient-id)
        (ok patient-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (record-visit
  (patient-id uint)
  (treatment-type (string-ascii 50))
  (notes (string-ascii 500))
)
  (let
    (
      (patient (map-get? patients { patient-id: patient-id }))
      (visits (map-get? patient-counter { patient-id: patient-id }))
    )
    (if (is-some patient)
      (let
        (
          (visit-num (+ (default-to u0 (get total-visits visits)) u1))
        )
        (begin
          (map-set patient-visits
            { patient-id: patient-id, visit-number: visit-num }
            {
              visit-date: burn-block-height,
              treatment-type: treatment-type,
              notes: notes
            }
          )
          (map-set patient-counter
            { patient-id: patient-id }
            { total-visits: visit-num }
          )
          (ok visit-num)
        )
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-patient (patient-id uint))
  (let
    (
      (patient (map-get? patients { patient-id: patient-id }))
    )
    (if (is-some patient)
      (begin
        (map-set patients
          { patient-id: patient-id }
          (merge (unwrap-panic patient) { active: false })
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-patient-condition
  (patient-id uint)
  (new-condition (string-ascii 200))
)
  (let
    (
      (patient (map-get? patients { patient-id: patient-id }))
    )
    (if (is-some patient)
      (begin
        (map-set patients
          { patient-id: patient-id }
          (merge (unwrap-panic patient) { condition: new-condition })
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)
