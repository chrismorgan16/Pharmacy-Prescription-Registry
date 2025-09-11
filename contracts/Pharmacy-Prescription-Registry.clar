(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_DOCTOR_NOT_VERIFIED (err u101))
(define-constant ERR_PRESCRIPTION_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_FILLED (err u103))
(define-constant ERR_EXPIRED (err u104))
(define-constant ERR_ALREADY_REGISTERED (err u105))


(define-constant AUDIT_PRESCRIPTION_ISSUED u200)
(define-constant AUDIT_PRESCRIPTION_FILLED u201)
(define-constant AUDIT_PRESCRIPTION_VIEWED u202)
(define-constant AUDIT_DOCTOR_REGISTERED u203)
(define-constant AUDIT_PATIENT_REGISTERED u204)

(define-data-var next-audit-id uint u1)

(define-data-var next-prescription-id uint u1)

(define-map verified-doctors 
  principal 
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    verified-at: uint
  }
)

(define-map patients
  principal
  {
    name: (string-ascii 100),
    date-of-birth: uint,
    registered-at: uint
  }
)

(define-map prescriptions
  uint
  {
    doctor: principal,
    patient: principal,
    medication: (string-ascii 200),
    dosage: (string-ascii 100),
    quantity: uint,
    refills: uint,
    issued-at: uint,
    expires-at: uint,
    filled: bool,
    filled-at: (optional uint),
    pharmacy: (optional principal)
  }
)

(define-read-only (get-doctor (doctor principal))
  (map-get? verified-doctors doctor)
)

(define-read-only (get-patient (patient principal))
  (map-get? patients patient)
)

(define-read-only (get-prescription (prescription-id uint))
  (map-get? prescriptions prescription-id)
)

(define-read-only (is-doctor-verified (doctor principal))
  (is-some (map-get? verified-doctors doctor))
)

(define-read-only (is-prescription-valid (prescription-id uint))
  (match (map-get? prescriptions prescription-id)
    prescription (and 
      (not (get filled prescription))
      (> (get expires-at prescription) stacks-block-height)
    )
    false
  )
)

(define-public (register-doctor (name (string-ascii 100)) (license-number (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? verified-doctors tx-sender)) ERR_ALREADY_REGISTERED)
    (ok (map-set verified-doctors tx-sender {
      name: name,
      license-number: license-number,
      verified-at: stacks-block-height
    }))
  )
)

(define-public (register-patient (name (string-ascii 100)) (date-of-birth uint))
  (begin
    (asserts! (is-none (map-get? patients tx-sender)) ERR_ALREADY_REGISTERED)
    (ok (map-set patients tx-sender {
      name: name,
      date-of-birth: date-of-birth,
      registered-at: stacks-block-height
    }))
  )
)

(define-public (issue-prescription 
  (patient principal)
  (medication (string-ascii 200))
  (dosage (string-ascii 100))
  (quantity uint)
  (refills uint)
  (days-valid uint)
)
  (let (
    (prescription-id (var-get next-prescription-id))
    (expires-at (+ stacks-block-height (* days-valid u144)))
  )
    (asserts! (is-doctor-verified tx-sender) ERR_DOCTOR_NOT_VERIFIED)
    (asserts! (is-some (map-get? patients patient)) ERR_PRESCRIPTION_NOT_FOUND)
    (map-set prescriptions prescription-id {
      doctor: tx-sender,
      patient: patient,
      medication: medication,
      dosage: dosage,
      quantity: quantity,
      refills: refills,
      issued-at: stacks-block-height,
      expires-at: expires-at,
      filled: false,
      filled-at: none,
      pharmacy: none
    })
    (var-set next-prescription-id (+ prescription-id u1))
    (ok prescription-id)
  )
)

(define-public (fill-prescription (prescription-id uint))
  (let (
    (prescription (unwrap! (map-get? prescriptions prescription-id) ERR_PRESCRIPTION_NOT_FOUND))
  )
    (asserts! (not (get filled prescription)) ERR_ALREADY_FILLED)
    (asserts! (> (get expires-at prescription) stacks-block-height) ERR_EXPIRED)
    (map-set prescriptions prescription-id (merge prescription {
      filled: true,
      filled-at: (some stacks-block-height),
      pharmacy: (some tx-sender)
    }))
    (ok true)
  )
)

(define-public (get-patient-prescriptions (patient principal))
  (ok (filter check-patient-prescription (list 
    u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
    u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
    u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60
    u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80
    u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100
  )))
)

(define-private (check-patient-prescription (prescription-id uint))
  (match (map-get? prescriptions prescription-id)
    prescription (is-eq (get patient prescription) tx-sender)
    false
  )
)

(define-public (verify-doctor-by-owner (doctor principal) (name (string-ascii 100)) (license-number (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (ok (map-set verified-doctors doctor {
      name: name,
      license-number: license-number,
      verified-at: stacks-block-height
    }))
  )
)

(define-read-only (get-prescription-count)
  (var-get next-prescription-id)
)

(define-read-only (get-contract-info)
  (ok {
    owner: CONTRACT_OWNER,
    total-prescriptions: (var-get next-prescription-id),
    current-block: stacks-block-height
  })
)



(define-map audit-log
  uint
  {
    event-type: uint,
    actor: principal,
    target-id: (optional uint),
    target-principal: (optional principal),
    timestamp: uint,
    block-height: uint,
    metadata: (string-ascii 200)
  }
)

(define-private (log-audit-event 
  (event-type uint)
  (target-id (optional uint))
  (target-principal (optional principal))
  (metadata (string-ascii 200))
)
  (let (
    (audit-id (var-get next-audit-id))
  )
    (map-set audit-log audit-id {
      event-type: event-type,
      actor: tx-sender,
      target-id: target-id,
      target-principal: target-principal,
      timestamp: stacks-block-height,
      block-height: stacks-block-height,
      metadata: metadata
    })
    (var-set next-audit-id (+ audit-id u1))
    audit-id
  )
)

(define-read-only (get-audit-entry (audit-id uint))
  (map-get? audit-log audit-id)
)

(define-read-only (get-prescription-audit-trail (prescription-id uint))
  (ok (list prescription-id))
)

(define-read-only (get-actor-audit-history (actor principal))
  (ok (list actor))
)

(define-read-only (get-audit-count)
  (var-get next-audit-id)
)

(define-public (audit-prescription-view (prescription-id uint))
  (begin
    (asserts! (is-some (map-get? prescriptions prescription-id)) ERR_PRESCRIPTION_NOT_FOUND)
    (log-audit-event AUDIT_PRESCRIPTION_VIEWED (some prescription-id) none "prescription-accessed")
    (ok true)
  )
)