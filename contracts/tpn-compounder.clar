;; TPN Compounder Contract
;; Manages Total Parenteral Nutrition formulation, preparation, and verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-calculation (err u103))
(define-constant err-not-verified (err u104))
(define-constant err-already-prepared (err u105))
(define-constant err-invalid-status (err u106))

;; Data Variables
(define-data-var patient-counter uint u0)
(define-data-var formulation-counter uint u0)
(define-data-var preparation-counter uint u0)
(define-data-var administration-counter uint u0)

;; Patient Profiles
(define-map patients
    { patient-id: uint }
    {
        physician: principal,
        weight-kg: uint,
        metabolic-rate: uint,
        medical-conditions: (string-utf8 500),
        created-at: uint,
        status: (string-ascii 20)
    }
)

;; TPN Formulations
(define-map formulations
    { formulation-id: uint }
    {
        patient-id: uint,
        pharmacist: principal,
        calories-per-day: uint,
        protein-grams: uint,
        dextrose-grams: uint,
        lipid-grams: uint,
        sodium-meq: uint,
        potassium-meq: uint,
        calcium-meq: uint,
        magnesium-meq: uint,
        phosphate-mmol: uint,
        multivitamins: bool,
        trace-elements: bool,
        osmolarity: uint,
        volume-ml: uint,
        calculated-at: uint,
        status: (string-ascii 20)
    }
)

;; Verification Records
(define-map verifications
    { formulation-id: uint }
    {
        verifying-pharmacist: principal,
        verified-at: uint,
        calculations-correct: bool,
        safety-checks-passed: bool,
        compatibility-confirmed: bool,
        notes: (string-utf8 300)
    }
)

;; Preparation Records
(define-map preparations
    { preparation-id: uint }
    {
        formulation-id: uint,
        preparing-pharmacist: principal,
        batch-number: (string-ascii 50),
        preparation-date: uint,
        expiration-date: uint,
        sterile-environment-confirmed: bool,
        ingredients-verified: bool,
        final-volume-ml: uint,
        preparation-notes: (string-utf8 500)
    }
)

;; Administration Records
(define-map administrations
    { administration-id: uint }
    {
        preparation-id: uint,
        patient-id: uint,
        nurse: principal,
        start-time: uint,
        infusion-rate-ml-per-hour: uint,
        adverse-events: bool,
        tolerance-status: (string-ascii 50),
        notes: (string-utf8 300)
    }
)

;; Read-only Functions

(define-read-only (get-patient (patient-id uint))
    (map-get? patients { patient-id: patient-id })
)

(define-read-only (get-formulation (formulation-id uint))
    (map-get? formulations { formulation-id: formulation-id })
)

(define-read-only (get-verification (formulation-id uint))
    (map-get? verifications { formulation-id: formulation-id })
)

(define-read-only (get-preparation (preparation-id uint))
    (map-get? preparations { preparation-id: preparation-id })
)

(define-read-only (get-administration (administration-id uint))
    (map-get? administrations { administration-id: administration-id })
)

(define-read-only (get-patient-counter)
    (ok (var-get patient-counter))
)

(define-read-only (get-formulation-counter)
    (ok (var-get formulation-counter))
)

;; Public Functions

(define-public (create-patient-profile
    (weight-kg uint)
    (metabolic-rate uint)
    (medical-conditions (string-utf8 500))
)
    (let
        (
            (new-patient-id (+ (var-get patient-counter) u1))
        )
        (map-set patients
            { patient-id: new-patient-id }
            {
                physician: tx-sender,
                weight-kg: weight-kg,
                metabolic-rate: metabolic-rate,
                medical-conditions: medical-conditions,
                created-at: block-height,
                status: "active"
            }
        )
        (var-set patient-counter new-patient-id)
        (ok new-patient-id)
    )
)

(define-public (calculate-tpn-formulation
    (patient-id uint)
    (calories-per-day uint)
    (protein-grams uint)
    (dextrose-grams uint)
    (lipid-grams uint)
    (sodium-meq uint)
    (potassium-meq uint)
    (calcium-meq uint)
    (magnesium-meq uint)
    (phosphate-mmol uint)
    (multivitamins bool)
    (trace-elements bool)
    (osmolarity uint)
    (volume-ml uint)
)
    (let
        (
            (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
            (new-formulation-id (+ (var-get formulation-counter) u1))
        )
        (asserts! (> calories-per-day u0) err-invalid-calculation)
        (asserts! (> volume-ml u0) err-invalid-calculation)
        (map-set formulations
            { formulation-id: new-formulation-id }
            {
                patient-id: patient-id,
                pharmacist: tx-sender,
                calories-per-day: calories-per-day,
                protein-grams: protein-grams,
                dextrose-grams: dextrose-grams,
                lipid-grams: lipid-grams,
                sodium-meq: sodium-meq,
                potassium-meq: potassium-meq,
                calcium-meq: calcium-meq,
                magnesium-meq: magnesium-meq,
                phosphate-mmol: phosphate-mmol,
                multivitamins: multivitamins,
                trace-elements: trace-elements,
                osmolarity: osmolarity,
                volume-ml: volume-ml,
                calculated-at: block-height,
                status: "calculated"
            }
        )
        (var-set formulation-counter new-formulation-id)
        (ok new-formulation-id)
    )
)

(define-public (verify-calculation
    (formulation-id uint)
    (calculations-correct bool)
    (safety-checks-passed bool)
    (compatibility-confirmed bool)
    (notes (string-utf8 300))
)
    (let
        (
            (formulation (unwrap! (map-get? formulations { formulation-id: formulation-id }) err-not-found))
        )
        (asserts! (not (is-eq tx-sender (get pharmacist formulation))) err-unauthorized)
        (asserts! (is-eq (get status formulation) "calculated") err-invalid-status)
        (map-set verifications
            { formulation-id: formulation-id }
            {
                verifying-pharmacist: tx-sender,
                verified-at: block-height,
                calculations-correct: calculations-correct,
                safety-checks-passed: safety-checks-passed,
                compatibility-confirmed: compatibility-confirmed,
                notes: notes
            }
        )
        (if (and (and calculations-correct safety-checks-passed) compatibility-confirmed)
            (map-set formulations
                { formulation-id: formulation-id }
                (merge formulation { status: "verified" })
            )
            (map-set formulations
                { formulation-id: formulation-id }
                (merge formulation { status: "rejected" })
            )
        )
        (ok true)
    )
)

(define-public (prepare-solution
    (formulation-id uint)
    (batch-number (string-ascii 50))
    (expiration-date uint)
    (sterile-environment-confirmed bool)
    (ingredients-verified bool)
    (final-volume-ml uint)
    (preparation-notes (string-utf8 500))
)
    (let
        (
            (formulation (unwrap! (map-get? formulations { formulation-id: formulation-id }) err-not-found))
            (verification (unwrap! (map-get? verifications { formulation-id: formulation-id }) err-not-verified))
            (new-preparation-id (+ (var-get preparation-counter) u1))
        )
        (asserts! (is-eq (get status formulation) "verified") err-not-verified)
        (asserts! (get calculations-correct verification) err-not-verified)
        (asserts! sterile-environment-confirmed err-invalid-status)
        (asserts! ingredients-verified err-invalid-status)
        (map-set preparations
            { preparation-id: new-preparation-id }
            {
                formulation-id: formulation-id,
                preparing-pharmacist: tx-sender,
                batch-number: batch-number,
                preparation-date: block-height,
                expiration-date: expiration-date,
                sterile-environment-confirmed: sterile-environment-confirmed,
                ingredients-verified: ingredients-verified,
                final-volume-ml: final-volume-ml,
                preparation-notes: preparation-notes
            }
        )
        (map-set formulations
            { formulation-id: formulation-id }
            (merge formulation { status: "prepared" })
        )
        (var-set preparation-counter new-preparation-id)
        (ok new-preparation-id)
    )
)

(define-public (record-administration
    (preparation-id uint)
    (patient-id uint)
    (infusion-rate-ml-per-hour uint)
    (adverse-events bool)
    (tolerance-status (string-ascii 50))
    (notes (string-utf8 300))
)
    (let
        (
            (preparation (unwrap! (map-get? preparations { preparation-id: preparation-id }) err-not-found))
            (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
            (new-administration-id (+ (var-get administration-counter) u1))
        )
        (asserts! (> infusion-rate-ml-per-hour u0) err-invalid-calculation)
        (map-set administrations
            { administration-id: new-administration-id }
            {
                preparation-id: preparation-id,
                patient-id: patient-id,
                nurse: tx-sender,
                start-time: block-height,
                infusion-rate-ml-per-hour: infusion-rate-ml-per-hour,
                adverse-events: adverse-events,
                tolerance-status: tolerance-status,
                notes: notes
            }
        )
        (var-set administration-counter new-administration-id)
        (ok new-administration-id)
    )
)

(define-public (flag-adverse-event
    (administration-id uint)
    (event-notes (string-utf8 300))
)
    (let
        (
            (administration (unwrap! (map-get? administrations { administration-id: administration-id }) err-not-found))
        )
        (map-set administrations
            { administration-id: administration-id }
            (merge administration {
                adverse-events: true,
                notes: event-notes
            })
        )
        (ok true)
    )
)

(define-public (update-patient-status
    (patient-id uint)
    (new-status (string-ascii 20))
)
    (let
        (
            (patient (unwrap! (map-get? patients { patient-id: patient-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get physician patient)) err-unauthorized)
        (map-set patients
            { patient-id: patient-id }
            (merge patient { status: new-status })
        )
        (ok true)
    )
)

(define-public (adjust-formulation
    (original-formulation-id uint)
    (calories-per-day uint)
    (protein-grams uint)
    (dextrose-grams uint)
    (lipid-grams uint)
    (volume-ml uint)
)
    (let
        (
            (original-formulation (unwrap! (map-get? formulations { formulation-id: original-formulation-id }) err-not-found))
            (patient-id (get patient-id original-formulation))
        )
        (calculate-tpn-formulation
            patient-id
            calories-per-day
            protein-grams
            dextrose-grams
            lipid-grams
            (get sodium-meq original-formulation)
            (get potassium-meq original-formulation)
            (get calcium-meq original-formulation)
            (get magnesium-meq original-formulation)
            (get phosphate-mmol original-formulation)
            (get multivitamins original-formulation)
            (get trace-elements original-formulation)
            (get osmolarity original-formulation)
            volume-ml
        )
    )
)


;; title: tpn-compounder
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

