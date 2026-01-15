;; Livestock Vaccine Tracking Platform
;; A comprehensive system for recording and verifying animal vaccinations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-animal-not-found (err u102))
(define-constant err-veterinarian-not-found (err u103))
(define-constant err-animal-already-exists (err u104))
(define-constant err-veterinarian-already-exists (err u105))
(define-constant err-invalid-vaccination-id (err u106))
(define-constant err-vaccination-not-found (err u107))
(define-constant err-invalid-input (err u108))
(define-constant err-not-animal-owner (err u109))
(define-constant err-transfer-to-self (err u110))

;; Data Variables
(define-data-var next-animal-id uint u1)
(define-data-var next-vaccination-id uint u1)

;; Data Maps

;; Veterinarian registry with credentials and authorization status
(define-map veterinarians
  principal
  {
    license-number: (string-ascii 50),
    name: (string-utf8 100),
    specialization: (string-utf8 50),
    registration-date: uint,
    is-active: bool
  }
)

;; Animal registry with owner and basic information
(define-map animals
  uint
  {
    owner: principal,
    species: (string-utf8 50),
    breed: (string-utf8 50),
    birth-date: uint,
    registration-date: uint,
    identification-tag: (string-ascii 50)
  }
)

;; Vaccination records for each animal
(define-map vaccination-records
  uint
  {
    animal-id: uint,
    vaccine-name: (string-utf8 100),
    vaccine-batch: (string-ascii 50),
    administered-by: principal,
    administration-date: uint,
    expiration-date: uint,
    next-dose-date: (optional uint),
    dosage: (string-utf8 50),
    notes: (string-utf8 200)
  }
)

;; Track vaccination count per animal
(define-map animal-vaccination-count
  uint
  uint
)

;; Map vaccination IDs to animal IDs for efficient lookup
(define-map animal-vaccinations
  { animal-id: uint, vaccination-index: uint }
  uint
)

;; Track total vaccinations administered by each veterinarian
(define-map veterinarian-vaccination-count
  principal
  uint
)

;; Read-only functions

;; Check if a principal is an authorized veterinarian
(define-read-only (is-veterinarian-authorized (vet principal))
  (match (map-get? veterinarians vet)
    veterinarian (ok (get is-active veterinarian))
    (ok false)
  )
)

;; Get veterinarian details
(define-read-only (get-veterinarian-info (vet principal))
  (ok (map-get? veterinarians vet))
)

;; Get animal information by ID
(define-read-only (get-animal-info (animal-id uint))
  (ok (map-get? animals animal-id))
)

;; Get vaccination record by vaccination ID
(define-read-only (get-vaccination-record (vaccination-id uint))
  (ok (map-get? vaccination-records vaccination-id))
)

;; Get total vaccination count for an animal
(define-read-only (get-animal-vaccination-count (animal-id uint))
  (ok (default-to u0 (map-get? animal-vaccination-count animal-id)))
)

;; Get specific vaccination for an animal by index
(define-read-only (get-animal-vaccination-by-index (animal-id uint) (vaccination-index uint))
  (match (map-get? animal-vaccinations { animal-id: animal-id, vaccination-index: vaccination-index })
    vaccination-id (ok (map-get? vaccination-records vaccination-id))
    (err err-vaccination-not-found)
  )
)

;; Get total vaccinations administered by a veterinarian
(define-read-only (get-veterinarian-vaccination-count (vet principal))
  (ok (default-to u0 (map-get? veterinarian-vaccination-count vet)))
)

;; Check if animal exists
(define-read-only (animal-exists (animal-id uint))
  (ok (is-some (map-get? animals animal-id)))
)

;; Check vaccination status - whether animal has any unexpired vaccinations
(define-read-only (check-vaccination-status (animal-id uint) (vaccine-name (string-utf8 100)) (current-block uint))
  (let
    (
      (count (default-to u0 (map-get? animal-vaccination-count animal-id)))
    )
    (ok (fold check-single-vaccination-status
      (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19)
      {
        animal-id: animal-id,
        vaccine-name: vaccine-name,
        current-time: current-block,
        max-count: count,
        found: false
      }
    ))
  )
)

;; Helper function to check vaccination status using fold
(define-private (check-single-vaccination-status
  (index uint)
  (state { animal-id: uint, vaccine-name: (string-utf8 100), current-time: uint, max-count: uint, found: bool }))
  (if (or (get found state) (>= index (get max-count state)))
    state
    (match (map-get? animal-vaccinations { animal-id: (get animal-id state), vaccination-index: index })
      vaccination-id
        (match (map-get? vaccination-records vaccination-id)
          record
            (if (and 
                  (is-eq (get vaccine-name record) (get vaccine-name state))
                  (> (get expiration-date record) (get current-time state)))
              (merge state { found: true })
              state
            )
          state
        )
      state
    )
  )
)

;; Get the current animal ID counter
(define-read-only (get-next-animal-id)
  (ok (var-get next-animal-id))
)

;; Get the current vaccination ID counter
(define-read-only (get-next-vaccination-id)
  (ok (var-get next-vaccination-id))
)

;; Public functions

;; Register a new veterinarian (only contract owner)
(define-public (register-veterinarian 
  (vet principal) 
  (license-number (string-ascii 50)) 
  (name (string-utf8 100)) 
  (specialization (string-utf8 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? veterinarians vet)) err-veterinarian-already-exists)
    (asserts! (> (len license-number) u0) err-invalid-input)
    (asserts! (> (len name) u0) err-invalid-input)
    (ok (map-set veterinarians vet {
      license-number: license-number,
      name: name,
      specialization: specialization,
      registration-date: stacks-block-height,
      is-active: true
    }))
  )
)

;; Remove or deactivate a veterinarian (only contract owner)
(define-public (remove-veterinarian (vet principal))
  (let
    (
      (vet-data (unwrap! (map-get? veterinarians vet) err-veterinarian-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set veterinarians vet (merge vet-data { is-active: false })))
  )
)

;; Reactivate a veterinarian (only contract owner)
(define-public (reactivate-veterinarian (vet principal))
  (let
    (
      (vet-data (unwrap! (map-get? veterinarians vet) err-veterinarian-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set veterinarians vet (merge vet-data { is-active: true })))
  )
)

;; Register a new animal
(define-public (register-animal 
  (species (string-utf8 50)) 
  (breed (string-utf8 50)) 
  (birth-date uint) 
  (identification-tag (string-ascii 50)))
  (let
    (
      (animal-id (var-get next-animal-id))
    )
    (asserts! (> (len species) u0) err-invalid-input)
    (asserts! (> (len breed) u0) err-invalid-input)
    (asserts! (> (len identification-tag) u0) err-invalid-input)
    (asserts! (<= birth-date stacks-block-height) err-invalid-input)
    (map-set animals animal-id {
      owner: tx-sender,
      species: species,
      breed: breed,
      birth-date: birth-date,
      registration-date: stacks-block-height,
      identification-tag: identification-tag
    })
    (map-set animal-vaccination-count animal-id u0)
    (var-set next-animal-id (+ animal-id u1))
    (ok animal-id)
  )
)

;; Transfer animal ownership
(define-public (transfer-animal-ownership (animal-id uint) (new-owner principal))
  (let
    (
      (animal-data (unwrap! (map-get? animals animal-id) err-animal-not-found))
    )
    (asserts! (is-eq tx-sender (get owner animal-data)) err-not-animal-owner)
    (asserts! (not (is-eq tx-sender new-owner)) err-transfer-to-self)
    (ok (map-set animals animal-id (merge animal-data { owner: new-owner })))
  )
)

;; Administer a vaccine (only authorized veterinarians)
(define-public (administer-vaccine
  (animal-id uint)
  (vaccine-name (string-utf8 100))
  (vaccine-batch (string-ascii 50))
  (expiration-date uint)
  (next-dose-date (optional uint))
  (dosage (string-utf8 50))
  (notes (string-utf8 200)))
  (let
    (
      (vaccination-id (var-get next-vaccination-id))
      (vet-data (unwrap! (map-get? veterinarians tx-sender) err-not-authorized))
      (animal-data (unwrap! (map-get? animals animal-id) err-animal-not-found))
      (current-count (default-to u0 (map-get? animal-vaccination-count animal-id)))
      (vet-count (default-to u0 (map-get? veterinarian-vaccination-count tx-sender)))
    )
    (asserts! (get is-active vet-data) err-not-authorized)
    (asserts! (> (len vaccine-name) u0) err-invalid-input)
    (asserts! (> (len vaccine-batch) u0) err-invalid-input)
    (asserts! (> expiration-date stacks-block-height) err-invalid-input)
    (asserts! (> (len dosage) u0) err-invalid-input)
    
    ;; Create vaccination record
    (map-set vaccination-records vaccination-id {
      animal-id: animal-id,
      vaccine-name: vaccine-name,
      vaccine-batch: vaccine-batch,
      administered-by: tx-sender,
      administration-date: stacks-block-height,
      expiration-date: expiration-date,
      next-dose-date: next-dose-date,
      dosage: dosage,
      notes: notes
    })
    
    ;; Link vaccination to animal
    (map-set animal-vaccinations 
      { animal-id: animal-id, vaccination-index: current-count } 
      vaccination-id)
    
    ;; Update counters
    (map-set animal-vaccination-count animal-id (+ current-count u1))
    (map-set veterinarian-vaccination-count tx-sender (+ vet-count u1))
    (var-set next-vaccination-id (+ vaccination-id u1))
    
    (ok vaccination-id)
  )
)

;; Update animal information (only owner)
(define-public (update-animal-info
  (animal-id uint)
  (species (string-utf8 50))
  (breed (string-utf8 50))
  (identification-tag (string-ascii 50)))
  (let
    (
      (animal-data (unwrap! (map-get? animals animal-id) err-animal-not-found))
    )
    (asserts! (is-eq tx-sender (get owner animal-data)) err-not-animal-owner)
    (asserts! (> (len species) u0) err-invalid-input)
    (asserts! (> (len breed) u0) err-invalid-input)
    (asserts! (> (len identification-tag) u0) err-invalid-input)
    (ok (map-set animals animal-id (merge animal-data {
      species: species,
      breed: breed,
      identification-tag: identification-tag
    })))
  )
)

;; Get comprehensive animal health report
(define-read-only (get-animal-health-report (animal-id uint))
  (let
    (
      (animal-data (unwrap! (map-get? animals animal-id) err-animal-not-found))
      (vacc-count (default-to u0 (map-get? animal-vaccination-count animal-id)))
    )
    (ok {
      animal-info: animal-data,
      total-vaccinations: vacc-count,
      last-updated: stacks-block-height
    })
  )
)

;; Batch query - check multiple animals' vaccination status
(define-read-only (get-animals-status (animal-ids (list 10 uint)))
  (ok (map get-animal-basic-status animal-ids))
)

;; Helper for batch query
(define-private (get-animal-basic-status (animal-id uint))
  {
    animal-id: animal-id,
    exists: (is-some (map-get? animals animal-id)),
    vaccination-count: (default-to u0 (map-get? animal-vaccination-count animal-id))
  }
)

;; Verify vaccine authenticity by batch number
(define-read-only (verify-vaccine-batch (animal-id uint) (batch-number (string-ascii 50)))
  (let
    (
      (count (default-to u0 (map-get? animal-vaccination-count animal-id)))
    )
    (ok (fold check-batch-match
      (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19)
      {
        animal-id: animal-id,
        batch-number: batch-number,
        max-count: count,
        found: false
      }
    ))
  )
)

;; Helper to verify batch using fold
(define-private (check-batch-match
  (index uint)
  (state { animal-id: uint, batch-number: (string-ascii 50), max-count: uint, found: bool }))
  (if (or (get found state) (>= index (get max-count state)))
    state
    (match (map-get? animal-vaccinations { animal-id: (get animal-id state), vaccination-index: index })
      vaccination-id
        (match (map-get? vaccination-records vaccination-id)
          record
            (if (is-eq (get vaccine-batch record) (get batch-number state))
              (merge state { found: true })
              state
            )
          state
        )
      state
    )
  )
)


