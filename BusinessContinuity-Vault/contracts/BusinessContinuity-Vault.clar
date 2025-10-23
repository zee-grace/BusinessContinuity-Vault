;; Business Continuity Vault
;; Secure storage and transfer of business credentials to beneficiaries

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-inactive (err u104))

;; Data Variables
(define-data-var vault-count uint u0)

;; Data Maps
(define-map vaults
    { vault-id: uint }
    {
        owner: principal,
        title: (string-ascii 100),
        encrypted-data: (string-ascii 500),
        beneficiary: principal,
        is-active: bool,
        created-at: uint,
        transferred: bool
    }
)

(define-map user-vaults
    { user: principal }
    { vault-ids: (list 50 uint) }
)

;; Read-only functions
(define-read-only (get-vault (vault-id uint))
    (map-get? vaults { vault-id: vault-id })
)

(define-read-only (get-user-vaults (user principal))
    (default-to 
        { vault-ids: (list) }
        (map-get? user-vaults { user: user })
    )
)

(define-read-only (get-vault-count)
    (ok (var-get vault-count))
)

(define-read-only (can-access-vault (vault-id uint) (user principal))
    (match (map-get? vaults { vault-id: vault-id })
        vault-data 
            (ok (or 
                (is-eq user (get owner vault-data))
                (and 
                    (is-eq user (get beneficiary vault-data))
                    (get is-active vault-data)
                )
            ))
        (ok false)
    )
)

;; Private functions
(define-private (add-vault-to-user (user principal) (vault-id uint))
    (let
        (
            (current-vaults (get vault-ids (get-user-vaults user)))
        )
        (map-set user-vaults
            { user: user }
            { vault-ids: (unwrap-panic (as-max-len? (append current-vaults vault-id) u50)) }
        )
    )
)

;; Public functions
(define-public (create-vault 
    (title (string-ascii 100))
    (encrypted-data (string-ascii 500))
    (beneficiary principal)
)
    (let
        (
            (new-vault-id (+ (var-get vault-count) u1))
        )
        (asserts! (not (is-eq tx-sender beneficiary)) err-unauthorized)
        
        (map-set vaults
            { vault-id: new-vault-id }
            {
                owner: tx-sender,
                title: title,
                encrypted-data: encrypted-data,
                beneficiary: beneficiary,
                is-active: true,
                created-at: stacks-block-height,
                transferred: false
            }
        )
        
        (add-vault-to-user tx-sender new-vault-id)
        (add-vault-to-user beneficiary new-vault-id)
        (var-set vault-count new-vault-id)
        
        (ok new-vault-id)
    )
)

(define-public (update-vault-data
    (vault-id uint)
    (new-encrypted-data (string-ascii 500))
)
    (let
        (
            (vault-data (unwrap! (map-get? vaults { vault-id: vault-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner vault-data)) err-unauthorized)
        (asserts! (get is-active vault-data) err-inactive)
        (asserts! (not (get transferred vault-data)) err-unauthorized)
        
        (map-set vaults
            { vault-id: vault-id }
            (merge vault-data { encrypted-data: new-encrypted-data })
        )
        
        (ok true)
    )
)

(define-public (update-beneficiary
    (vault-id uint)
    (new-beneficiary principal)
)
    (let
        (
            (vault-data (unwrap! (map-get? vaults { vault-id: vault-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner vault-data)) err-unauthorized)
        (asserts! (get is-active vault-data) err-inactive)
        (asserts! (not (is-eq tx-sender new-beneficiary)) err-unauthorized)
        
        (map-set vaults
            { vault-id: vault-id }
            (merge vault-data { beneficiary: new-beneficiary })
        )
        
        (add-vault-to-user new-beneficiary vault-id)
        
        (ok true)
    )
)

(define-public (activate-transfer (vault-id uint))
    (let
        (
            (vault-data (unwrap! (map-get? vaults { vault-id: vault-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner vault-data)) err-unauthorized)
        (asserts! (get is-active vault-data) err-inactive)
        
        (map-set vaults
            { vault-id: vault-id }
            (merge vault-data { transferred: true })
        )
        
        (ok true)
    )
)

(define-public (deactivate-vault (vault-id uint))
    (let
        (
            (vault-data (unwrap! (map-get? vaults { vault-id: vault-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner vault-data)) err-unauthorized)
        
        (map-set vaults
            { vault-id: vault-id }
            (merge vault-data { is-active: false })
        )
        
        (ok true)
    )
)

(define-public (reactivate-vault (vault-id uint))
    (let
        (
            (vault-data (unwrap! (map-get? vaults { vault-id: vault-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner vault-data)) err-unauthorized)
        
        (map-set vaults
            { vault-id: vault-id }
            (merge vault-data { is-active: true })
        )
        
        (ok true)
    )
)