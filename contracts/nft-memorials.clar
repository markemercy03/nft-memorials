;; NFT Memorials - Preserve Personal Stories and Legacies On-Chain
;; A smart contract for creating permanent memorial NFTs with biographical content,
;; tribute systems, and access control mechanisms.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-memorial (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-no-access (err u105))
(define-constant err-invalid-category (err u106))
(define-constant err-transfer-failed (err u107))

;; Memorial categories
(define-constant category-tribute u1)
(define-constant category-biography u2)
(define-constant category-milestone u3)
(define-constant category-family-history u4)

;; Data Variables
(define-data-var memorial-id-counter uint u0)
(define-data-var total-memorials uint u0)

;; Data Maps

;; Memorial metadata storage
(define-map memorials
  { memorial-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    story: (string-utf8 2000),
    category: uint,
    created-at: uint,
    is-public: bool,
    media-uri: (optional (string-ascii 256)),
    tribute-count: uint
  }
)

;; NFT ownership tracking
(define-map memorial-owners
  { memorial-id: uint }
  { owner: principal }
)

;; Access permissions for private memorials
(define-map access-permissions
  { memorial-id: uint, viewer: principal }
  { granted: bool }
)

;; Tribute storage - community contributions
(define-map tributes
  { memorial-id: uint, tribute-id: uint }
  {
    author: principal,
    message: (string-utf8 500),
    created-at: uint
  }
)

;; Tribute counter per memorial
(define-map memorial-tribute-counters
  { memorial-id: uint }
  { count: uint }
)

;; User memorial count tracking
(define-map user-memorial-counts
  { owner: principal }
  { count: uint }
)

;; SIP-009 NFT trait (simplified for standalone contract)
(define-read-only (get-last-token-id)
  (ok (var-get memorial-id-counter))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (get media-uri (unwrap! (map-get? memorials { memorial-id: token-id }) (err err-not-found))))
)

(define-read-only (get-owner (token-id uint))
  (ok (get owner (unwrap! (map-get? memorial-owners { memorial-id: token-id }) (err err-not-found))))
)

;; Private Functions

(define-private (is-valid-category (category uint))
  (or 
    (is-eq category category-tribute)
    (or
      (is-eq category category-biography)
      (or
        (is-eq category category-milestone)
        (is-eq category category-family-history)
      )
    )
  )
)

(define-private (increment-user-memorial-count (owner principal))
  (let
    (
      (current-count (default-to u0 (get count (map-get? user-memorial-counts { owner: owner }))))
    )
    (map-set user-memorial-counts
      { owner: owner }
      { count: (+ current-count u1) }
    )
  )
)

;; Public Functions

;; Create a new memorial NFT
(define-public (create-memorial
    (title (string-ascii 100))
    (description (string-utf8 500))
    (story (string-utf8 2000))
    (category uint)
    (is-public bool)
    (media-uri (optional (string-ascii 256)))
  )
  (let
    (
      (new-memorial-id (+ (var-get memorial-id-counter) u1))
      (creator tx-sender)
    )
    ;; Validate category
    (asserts! (is-valid-category category) err-invalid-category)
    
    ;; Store memorial data
    (map-set memorials
      { memorial-id: new-memorial-id }
      {
        owner: creator,
        title: title,
        description: description,
        story: story,
        category: category,
        created-at: stacks-block-height,
        is-public: is-public,
        media-uri: media-uri,
        tribute-count: u0
      }
    )
    
    ;; Set ownership
    (map-set memorial-owners
      { memorial-id: new-memorial-id }
      { owner: creator }
    )
    
    ;; Initialize tribute counter
    (map-set memorial-tribute-counters
      { memorial-id: new-memorial-id }
      { count: u0 }
    )
    
    ;; Update counters
    (var-set memorial-id-counter new-memorial-id)
    (var-set total-memorials (+ (var-get total-memorials) u1))
    (increment-user-memorial-count creator)
    
    (ok new-memorial-id)
  )
)

;; Transfer memorial NFT to new owner
(define-public (transfer-memorial (memorial-id uint) (new-owner principal))
  (let
    (
      (current-owner (unwrap! (get owner (map-get? memorial-owners { memorial-id: memorial-id })) err-not-found))
      (memorial-data (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
    )
    ;; Verify sender is current owner
    (asserts! (is-eq tx-sender current-owner) err-unauthorized)
    
    ;; Update ownership in both maps
    (map-set memorial-owners
      { memorial-id: memorial-id }
      { owner: new-owner }
    )
    
    (map-set memorials
      { memorial-id: memorial-id }
      (merge memorial-data { owner: new-owner })
    )
    
    (ok true)
  )
)

;; Grant access to view a private memorial
(define-public (grant-access (memorial-id uint) (viewer principal))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
    )
    ;; Only owner can grant access
    (asserts! (is-eq tx-sender (get owner memorial)) err-unauthorized)
    
    ;; Set permission
    (map-set access-permissions
      { memorial-id: memorial-id, viewer: viewer }
      { granted: true }
    )
    
    (ok true)
  )
)

;; Revoke access to view a private memorial
(define-public (revoke-access (memorial-id uint) (viewer principal))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
    )
    ;; Only owner can revoke access
    (asserts! (is-eq tx-sender (get owner memorial)) err-unauthorized)
    
    ;; Remove permission
    (map-delete access-permissions { memorial-id: memorial-id, viewer: viewer })
    
    (ok true)
  )
)

;; Add a tribute to a memorial
(define-public (add-tribute (memorial-id uint) (message (string-utf8 500)))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
      (tribute-counter (unwrap! (map-get? memorial-tribute-counters { memorial-id: memorial-id }) err-not-found))
      (new-tribute-id (+ (get count tribute-counter) u1))
    )
    ;; Store tribute
    (map-set tributes
      { memorial-id: memorial-id, tribute-id: new-tribute-id }
      {
        author: tx-sender,
        message: message,
        created-at: stacks-block-height
      }
    )
    
    ;; Update tribute counter for memorial
    (map-set memorial-tribute-counters
      { memorial-id: memorial-id }
      { count: new-tribute-id }
    )
    
    ;; Update tribute count in memorial
    (map-set memorials
      { memorial-id: memorial-id }
      (merge memorial { tribute-count: new-tribute-id })
    )
    
    (ok new-tribute-id)
  )
)

;; Read-Only Functions

;; Check if user has access to view a memorial
(define-read-only (has-access (memorial-id uint) (viewer principal))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
    )
    (if (get is-public memorial)
      (ok true)
      (if (is-eq viewer (get owner memorial))
        (ok true)
        (ok (default-to false (get granted (map-get? access-permissions { memorial-id: memorial-id, viewer: viewer }))))
      )
    )
  )
)

;; Get memorial details (respects access control)
(define-read-only (get-memorial (memorial-id uint) (viewer principal))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
      (has-permission (unwrap! (has-access memorial-id viewer) err-no-access))
    )
    (asserts! has-permission err-no-access)
    (ok memorial)
  )
)

;; Get memorial basic info (public data only)
(define-read-only (get-memorial-info (memorial-id uint))
  (let
    (
      (memorial (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found))
    )
    (ok {
      owner: (get owner memorial),
      title: (get title memorial),
      category: (get category memorial),
      created-at: (get created-at memorial),
      is-public: (get is-public memorial),
      tribute-count: (get tribute-count memorial)
    })
  )
)

;; Get tribute by ID
(define-read-only (get-tribute (memorial-id uint) (tribute-id uint))
  (ok (map-get? tributes { memorial-id: memorial-id, tribute-id: tribute-id }))
)

;; Get total tribute count for a memorial
(define-read-only (get-tribute-count (memorial-id uint))
  (ok (default-to u0 (get count (map-get? memorial-tribute-counters { memorial-id: memorial-id }))))
)

;; Get total memorials created
(define-read-only (get-total-memorials)
  (ok (var-get total-memorials))
)

;; Get user's memorial count
(define-read-only (get-user-memorial-count (owner principal))
  (ok (default-to u0 (get count (map-get? user-memorial-counts { owner: owner }))))
)

;; Get memorial owner
(define-read-only (get-memorial-owner (memorial-id uint))
  (ok (get owner (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found)))
)

;; Check if memorial is public
(define-read-only (is-memorial-public (memorial-id uint))
  (ok (get is-public (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found)))
)

;; Get memorial category
(define-read-only (get-memorial-category (memorial-id uint))
  (ok (get category (unwrap! (map-get? memorials { memorial-id: memorial-id }) err-not-found)))
)

;; title: nft-memorials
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

