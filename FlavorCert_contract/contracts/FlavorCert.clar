;; title: FlavorCert
;; version: 1.0.0
;; summary: Issues tokens for spice batches, providing on-chain authentication and origin proof against counterfeiting
;; description: A smart contract that allows certified producers to register spice batches with unique identifiers,
;;              origin information, and quality certifications. Each batch receives a unique NFT-like token for authentication.

;; traits
;;

;; token definitions
;; Non-fungible token for each spice batch
(define-non-fungible-token spice-batch uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-invalid-batch (err u104))
(define-constant err-producer-not-certified (err u105))

;; data vars
;;
(define-data-var batch-id-nonce uint u0)

;; data maps
;;

;; Map to store certified producers
(define-map certified-producers
    principal
    {
        name: (string-ascii 100),
        location: (string-ascii 100),
        certified-at: uint,
        active: bool
    }
)

;; Map to store spice batch information
(define-map spice-batches
    uint ;; batch-id
    {
        producer: principal,
        spice-type: (string-ascii 50),
        origin-country: (string-ascii 50),
        origin-region: (string-ascii 100),
        harvest-date: uint,
        certification-date: uint,
        weight-kg: uint,
        quality-grade: (string-ascii 20),
        certifier: principal,
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Map to track batch authenticity verifications
(define-map batch-verifications
    uint ;; batch-id
    {
        verification-count: uint,
        last-verified: uint
    }
)

;; public functions
;;

;; Add a certified producer (only contract owner)
(define-public (add-certified-producer (producer principal) (name (string-ascii 100)) (location (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? certified-producers producer)) err-already-exists)
        (ok (map-set certified-producers producer {
            name: name,
            location: location,
            certified-at: stacks-block-height,
            active: true
        }))
    )
)

;; Revoke producer certification
(define-public (revoke-producer (producer principal))
    (let ((producer-data (unwrap! (map-get? certified-producers producer) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set certified-producers producer
            (merge producer-data { active: false })
        ))
    )
)

;; Reactivate producer certification
(define-public (reactivate-producer (producer principal))
    (let ((producer-data (unwrap! (map-get? certified-producers producer) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set certified-producers producer
            (merge producer-data { active: true })
        ))
    )
)

;; Issue a new spice batch certificate
(define-public (issue-batch-certificate
    (spice-type (string-ascii 50))
    (origin-country (string-ascii 50))
    (origin-region (string-ascii 100))
    (harvest-date uint)
    (weight-kg uint)
    (quality-grade (string-ascii 20))
    (metadata-uri (optional (string-ascii 256)))
)
    (let
        (
            (batch-id (+ (var-get batch-id-nonce) u1))
            (producer-data (unwrap! (map-get? certified-producers tx-sender) err-producer-not-certified))
        )
        ;; Verify producer is active
        (asserts! (get active producer-data) err-not-authorized)

        ;; Mint NFT for this batch
        (try! (nft-mint? spice-batch batch-id tx-sender))

        ;; Store batch information
        (map-set spice-batches batch-id {
            producer: tx-sender,
            spice-type: spice-type,
            origin-country: origin-country,
            origin-region: origin-region,
            harvest-date: harvest-date,
            certification-date: stacks-block-height,
            weight-kg: weight-kg,
            quality-grade: quality-grade,
            certifier: contract-owner,
            metadata-uri: metadata-uri
        })

        ;; Initialize verification tracking
        (map-set batch-verifications batch-id {
            verification-count: u0,
            last-verified: u0
        })

        ;; Increment nonce
        (var-set batch-id-nonce batch-id)

        (ok batch-id)
    )
)

;; Transfer batch certificate to new owner
(define-public (transfer-batch (batch-id uint) (recipient principal))
    (let ((batch-owner (unwrap! (nft-get-owner? spice-batch batch-id) err-not-found)))
        (asserts! (is-eq tx-sender batch-owner) err-not-authorized)
        (nft-transfer? spice-batch batch-id tx-sender recipient)
    )
)

;; Verify batch authenticity (increments verification counter)
(define-public (verify-batch (batch-id uint))
    (let
        (
            (batch-data (unwrap! (map-get? spice-batches batch-id) err-not-found))
            (verification-data (unwrap! (map-get? batch-verifications batch-id) err-not-found))
        )
        (ok (map-set batch-verifications batch-id {
            verification-count: (+ (get verification-count verification-data) u1),
            last-verified: stacks-block-height
        }))
    )
)

;; read only functions
;;

;; Get producer information
(define-read-only (get-producer-info (producer principal))
    (map-get? certified-producers producer)
)

;; Get batch information
(define-read-only (get-batch-info (batch-id uint))
    (map-get? spice-batches batch-id)
)

;; Get batch verification stats
(define-read-only (get-batch-verifications (batch-id uint))
    (map-get? batch-verifications batch-id)
)

;; Get batch owner
(define-read-only (get-batch-owner (batch-id uint))
    (ok (nft-get-owner? spice-batch batch-id))
)

;; Check if producer is certified and active
(define-read-only (is-producer-certified (producer principal))
    (match (map-get? certified-producers producer)
        producer-data (ok (get active producer-data))
        (ok false)
    )
)

;; Get current batch ID nonce
(define-read-only (get-current-batch-id)
    (ok (var-get batch-id-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
