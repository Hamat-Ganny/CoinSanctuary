;; CoinSanctuary - A Digital Wealth Preservation Smart Contract
;; This contract manages user sanctuaries for secure wealth preservation

;; Constants
(define-constant sanctuary-guardian tx-sender)
(define-constant err-guardian-only (err u100))
(define-constant err-inadequate-reserves (err u101))
(define-constant err-invalid-quantity (err u102))
(define-constant err-sanctuary-absent (err u103))
(define-constant err-transaction-failed (err u104))
(define-constant err-sanctuary-exists (err u105))
(define-constant err-forbidden (err u106))

;; Data Variables
(define-data-var active-sanctuaries uint u0)
(define-data-var total-preserved uint u0)
(define-data-var operations-frozen bool false)

;; Data Maps
(define-map sanctuaries 
    principal 
    {
        reserves: uint,
        cumulative-preserved: uint,
        cumulative-released: uint,
        established-at: uint,
        last-transaction: uint
    }
)

(define-map sanctuary-profiles
    principal
    {
        title: (string-ascii 50),
        memo: (string-ascii 200)
    }
)

;; Read-only functions
(define-read-only (get-sanctuary (keeper principal))
    (map-get? sanctuaries keeper)
)

(define-read-only (get-sanctuary-reserves (keeper principal))
    (match (map-get? sanctuaries keeper)
        sanctuary (ok (get reserves sanctuary))
        (err err-sanctuary-absent)
    )
)

(define-read-only (get-sanctuary-profile (keeper principal))
    (map-get? sanctuary-profiles keeper)
)

(define-read-only (get-active-sanctuaries)
    (ok (var-get active-sanctuaries))
)

(define-read-only (get-total-preserved)
    (ok (var-get total-preserved))
)

(define-read-only (are-operations-frozen)
    (ok (var-get operations-frozen))
)

(define-read-only (get-sanctuary-guardian)
    (ok sanctuary-guardian)
)

;; Private functions
(define-private (sanctuary-established (keeper principal))
    (is-some (map-get? sanctuaries keeper))
)

;; Public functions
(define-public (establish-sanctuary (title (string-ascii 50)) (memo (string-ascii 200)))
    (let
        (
            (founder tx-sender)
            (current-tick stacks-block-height)
        )
        (asserts! (not (var-get operations-frozen)) err-forbidden)
        (asserts! (not (sanctuary-established founder)) err-sanctuary-exists)
        
        (map-set sanctuaries founder {
            reserves: u0,
            cumulative-preserved: u0,
            cumulative-released: u0,
            established-at: current-tick,
            last-transaction: current-tick
        })
        
        (map-set sanctuary-profiles founder {
            title: title,
            memo: memo
        })
        
        (var-set active-sanctuaries (+ (var-get active-sanctuaries) u1))
        (ok true)
    )
)

(define-public (preserve-wealth (quantity uint))
    (let
        (
            (preserver tx-sender)
            (current-tick stacks-block-height)
            (sanctuary-record (unwrap! (map-get? sanctuaries preserver) err-sanctuary-absent))
        )
        (asserts! (not (var-get operations-frozen)) err-forbidden)
        (asserts! (> quantity u0) err-invalid-quantity)
        
        ;; Transfer STX from preserver to contract
        (try! (stx-transfer? quantity preserver (as-contract tx-sender)))
        
        ;; Update sanctuary record
        (map-set sanctuaries preserver {
            reserves: (+ (get reserves sanctuary-record) quantity),
            cumulative-preserved: (+ (get cumulative-preserved sanctuary-record) quantity),
            cumulative-released: (get cumulative-released sanctuary-record),
            established-at: (get established-at sanctuary-record),
            last-transaction: current-tick
        })
        
        (var-set total-preserved (+ (var-get total-preserved) quantity))
        (ok quantity)
    )
)

(define-public (release-wealth (quantity uint))
    (let
        (
            (releaser tx-sender)
            (current-tick stacks-block-height)
            (sanctuary-record (unwrap! (map-get? sanctuaries releaser) err-sanctuary-absent))
            (current-reserves (get reserves sanctuary-record))
        )
        (asserts! (not (var-get operations-frozen)) err-forbidden)
        (asserts! (> quantity u0) err-invalid-quantity)
        (asserts! (>= current-reserves quantity) err-inadequate-reserves)
        
        ;; Transfer STX from contract to releaser
        (try! (as-contract (stx-transfer? quantity tx-sender releaser)))
        
        ;; Update sanctuary record
        (map-set sanctuaries releaser {
            reserves: (- current-reserves quantity),
            cumulative-preserved: (get cumulative-preserved sanctuary-record),
            cumulative-released: (+ (get cumulative-released sanctuary-record) quantity),
            established-at: (get established-at sanctuary-record),
            last-transaction: current-tick
        })
        
        (ok quantity)
    )
)

(define-public (modify-sanctuary-profile (title (string-ascii 50)) (memo (string-ascii 200)))
    (let
        (
            (modifier tx-sender)
        )
        (asserts! (sanctuary-established modifier) err-sanctuary-absent)
        
        (map-set sanctuary-profiles modifier {
            title: title,
            memo: memo
        })
        
        (ok true)
    )
)

;; Admin functions
(define-public (toggle-operations-freeze)
    (begin
        (asserts! (is-eq tx-sender sanctuary-guardian) err-guardian-only)
        (var-set operations-frozen (not (var-get operations-frozen)))
        (ok (var-get operations-frozen))
    )
)

(define-public (guardian-extraction (quantity uint) (beneficiary principal))
    (begin
        (asserts! (is-eq tx-sender sanctuary-guardian) err-guardian-only)
        (asserts! (> quantity u0) err-invalid-quantity)
        (try! (as-contract (stx-transfer? quantity tx-sender beneficiary)))
        (ok quantity)
    )
)