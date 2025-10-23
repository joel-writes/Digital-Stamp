;; PixelProof: Authenticated Image NFT Protocol
;; A SIP-009 compliant NFT contract for verifiable image ownership and provenance tracking
;; Enables creators to mint authenticated digital images with cryptographic proof of origin

(define-constant contract-deployer tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-TOKEN-NOT-FOUND (err u102))
(define-constant ERR-TOKEN-ALREADY-EXISTS (err u104))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u105))
(define-constant ERR-INVALID-METADATA (err u106))
(define-constant ERR-INVALID-RECIPIENT (err u107))
(define-constant ERR-INVALID-PRINCIPAL (err u108))
(define-constant ERR-SELF-APPROVAL (err u109))

(define-data-var current-token-supply uint u0)
(define-data-var base-metadata-uri (string-ascii 256) "https://api.pixelproof.io/contract-metadata")
(define-data-var is-minting-active bool true)

(define-map nft-ownership uint principal)
(define-map single-token-approval uint principal)
(define-map all-tokens-approval {owner: principal, operator: principal} bool)

(define-map image-provenance-data 
  uint 
  {
    ipfs-content-hash: (string-ascii 64),
    artwork-title: (string-utf8 128),
    artwork-description: (string-utf8 512),
    cryptographic-image-hash: (string-ascii 128),
    original-creator: principal,
    creation-block-height: uint
  }
)

(define-read-only (get-last-token-id)
  (ok (var-get current-token-supply))
)

(define-read-only (get-token-uri (token-id uint))
  (if (is-some (map-get? nft-ownership token-id))
    (ok (some (concat "https://api.pixelproof.io/metadata/" (convert-uint-to-string token-id))))
    (err ERR-TOKEN-NOT-FOUND)
  )
)

(define-read-only (get-owner (token-id uint))
  (ok (map-get? nft-ownership token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-TOKEN-OWNER)
    (asserts! (is-eq (some sender) (map-get? nft-ownership token-id)) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (is-eq recipient sender)) ERR-INVALID-RECIPIENT)
    (asserts! (not (is-eq recipient (as-contract tx-sender))) ERR-INVALID-RECIPIENT)
    
    (map-delete single-token-approval token-id)
    (map-set nft-ownership token-id recipient)
    
    (print {
      event-type: "transfer",
      token-id: token-id,
      sender: sender,
      recipient: recipient,
      block-height: stacks-block-height
    })
    (ok true)
  )
)

(define-public (set-approved (token-id uint) (approved principal))
  (let (
    (token-owner (unwrap! (map-get? nft-ownership token-id) ERR-TOKEN-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender token-owner) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (is-eq approved token-owner)) ERR-SELF-APPROVAL)
    (asserts! (not (is-eq approved (as-contract tx-sender))) ERR-INVALID-PRINCIPAL)
    
    (map-set single-token-approval token-id approved)
    (ok true)
  )
)

(define-public (set-approval-for-all (operator principal) (approved bool))
  (begin
    (asserts! (not (is-eq operator tx-sender)) ERR-SELF-APPROVAL)
    (asserts! (not (is-eq operator (as-contract tx-sender))) ERR-INVALID-PRINCIPAL)
    
    (map-set all-tokens-approval {owner: tx-sender, operator: operator} approved)
    (ok true)
  )
)

(define-read-only (get-approved (token-id uint))
  (ok (map-get? single-token-approval token-id))
)

(define-read-only (is-approved-for-all (owner principal) (operator principal))
  (default-to false (map-get? all-tokens-approval {owner: owner, operator: operator}))
)

(define-public (mint-authenticated-image 
  (recipient principal)
  (ipfs-content-hash (string-ascii 64))
  (artwork-title (string-utf8 128))
  (artwork-description (string-utf8 512))
  (cryptographic-image-hash (string-ascii 128))
)
  (let (
    (new-token-id (+ (var-get current-token-supply) u1))
  )
    (asserts! (var-get is-minting-active) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (is-eq recipient (as-contract tx-sender))) ERR-INVALID-RECIPIENT)
    (asserts! (> (len artwork-title) u0) ERR-INVALID-METADATA)
    (asserts! (<= (len artwork-title) u128) ERR-INVALID-METADATA)
    (asserts! (<= (len artwork-description) u512) ERR-INVALID-METADATA)
    (asserts! (> (len ipfs-content-hash) u0) ERR-INVALID-METADATA)
    (asserts! (<= (len ipfs-content-hash) u64) ERR-INVALID-METADATA)
    (asserts! (> (len cryptographic-image-hash) u0) ERR-INVALID-METADATA)
    (asserts! (<= (len cryptographic-image-hash) u128) ERR-INVALID-METADATA)
    
    (map-set nft-ownership new-token-id recipient)
    
    (map-set image-provenance-data new-token-id {
      ipfs-content-hash: ipfs-content-hash,
      artwork-title: artwork-title,
      artwork-description: artwork-description,
      cryptographic-image-hash: cryptographic-image-hash,
      original-creator: tx-sender,
      creation-block-height: stacks-block-height
    })
    
    (var-set current-token-supply new-token-id)
    
    (print {
      event-type: "mint",
      token-id: new-token-id,
      recipient: recipient,
      creator: tx-sender,
      ipfs-hash: ipfs-content-hash,
      image-hash: cryptographic-image-hash
    })
    
    (ok new-token-id)
  )
)

(define-read-only (get-image-provenance (token-id uint))
  (map-get? image-provenance-data token-id)
)

(define-public (toggle-minting-status (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-deployer) ERR-OWNER-ONLY)
    (var-set is-minting-active enabled)
    (ok true)
  )
)

(define-public (update-base-uri (new-uri (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender contract-deployer) ERR-OWNER-ONLY)
    (asserts! (> (len new-uri) u0) ERR-INVALID-METADATA)
    (asserts! (<= (len new-uri) u256) ERR-INVALID-METADATA)
    
    (var-set base-metadata-uri new-uri)
    (ok true)
  )
)

(define-read-only (does-token-exist (token-id uint))
  (is-some (map-get? nft-ownership token-id))
)

(define-read-only (get-contract-info)
  {
    name: "PixelProof: Authenticated Image NFT",
    version: "1.0.0",
    description: "SIP-009 compliant NFT protocol for cryptographically verified image provenance and ownership tracking",
    total-supply: (var-get current-token-supply),
    minting-enabled: (var-get is-minting-active),
    contract-uri: (var-get base-metadata-uri)
  }
)

(define-private (convert-uint-to-string (value uint))
  (if (<= value u9)
    (unwrap-panic (element-at "0123456789" value))
    (get accumulated-string (fold build-string-from-uint
      0x000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
      {remaining-value: value, accumulated-string: ""}))
  )
)

(define-private (build-string-from-uint (iteration (buff 1)) (state {remaining-value: uint, accumulated-string: (string-ascii 39)}))
  (if (> (get remaining-value state) u0)
    {
      remaining-value: (/ (get remaining-value state) u10),
      accumulated-string: (unwrap-panic (as-max-len? (concat (unwrap-panic (element-at "0123456789" (mod (get remaining-value state) u10))) (get accumulated-string state)) u39))
    }
    state
  )
)