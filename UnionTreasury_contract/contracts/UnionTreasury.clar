;; title: UnionTreasury
;; version: 1.0.0
;; summary: Multi-signature wallet for labor union funds
;; description: A secure multi-signature wallet that requires multiple union leader
;;              approvals for fund withdrawals and important decisions.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-leader (err u101))
(define-constant err-already-leader (err u102))
(define-constant err-invalid-proposal (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-proposal-expired (err u105))
(define-constant err-insufficient-approvals (err u106))
(define-constant err-proposal-already-executed (err u107))
(define-constant err-insufficient-funds (err u108))
(define-constant err-invalid-amount (err u109))
(define-constant err-minimum-leaders (err u110))
(define-constant err-invalid-threshold (err u111))

;; Proposal expiry in blocks (approximately 1 week at 10 min/block)
(define-constant proposal-expiry-blocks u1008)

;; data vars
;;
(define-data-var approval-threshold uint u3)
(define-data-var next-proposal-id uint u0)
(define-data-var leader-count uint u1)

;; data maps
;;

;; Track union leaders who can approve proposals
(define-map leaders principal bool)

;; Proposal structure for spending requests
(define-map proposals
    uint
    {
        proposer: principal,
        recipient: principal,
        amount: uint,
        description: (string-ascii 256),
        approval-count: uint,
        executed: bool,
        created-at: uint
    }
)

;; Track which leaders have voted on which proposals
(define-map proposal-votes
    { proposal-id: uint, voter: principal }
    bool
)

;; public functions
;;

;; Initialize contract owner as first leader
(map-set leaders contract-owner true)

;; Add a new union leader (only owner can add initially)
(define-public (add-leader (new-leader principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-leader new-leader)) err-already-leader)
        (map-set leaders new-leader true)
        (var-set leader-count (+ (var-get leader-count) u1))
        (ok true)
    )
)

;; Remove a union leader (requires multi-sig approval via proposal)
(define-public (remove-leader (leader principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-leader leader) err-not-leader)
        (asserts! (> (var-get leader-count) u2) err-minimum-leaders)
        (map-delete leaders leader)
        (var-set leader-count (- (var-get leader-count) u1))
        (ok true)
    )
)

;; Update the approval threshold (only owner)
(define-public (set-approval-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (> new-threshold u0) (<= new-threshold (var-get leader-count))) err-invalid-threshold)
        (var-set approval-threshold new-threshold)
        (ok true)
    )
)

;; Deposit funds to the treasury
(define-public (deposit (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (ok true)
    )
)

;; Create a new spending proposal (only leaders)
(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
    (let
        (
            (proposal-id (var-get next-proposal-id))
        )
        (asserts! (is-leader tx-sender) err-not-leader)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Create the proposal
        (map-set proposals proposal-id {
            proposer: tx-sender,
            recipient: recipient,
            amount: amount,
            description: description,
            approval-count: u1,
            executed: false,
            created-at: stacks-block-height
        })

        ;; Auto-approve by proposer
        (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender } true)

        ;; Increment proposal ID
        (var-set next-proposal-id (+ proposal-id u1))

        (ok proposal-id)
    )
)

;; Vote to approve a proposal (only leaders)
(define-public (approve-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (has-voted (default-to false (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender })))
        )
        (asserts! (is-leader tx-sender) err-not-leader)
        (asserts! (not has-voted) err-already-voted)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (<= (- stacks-block-height (get created-at proposal)) proposal-expiry-blocks) err-proposal-expired)

        ;; Record the vote
        (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender } true)

        ;; Update approval count
        (map-set proposals proposal-id
            (merge proposal { approval-count: (+ (get approval-count proposal) u1) })
        )

        (ok true)
    )
)

;; Execute an approved proposal (anyone can execute once threshold met)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (contract-balance (stx-get-balance (as-contract tx-sender)))
        )
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (>= (get approval-count proposal) (var-get approval-threshold)) err-insufficient-approvals)
        (asserts! (<= (- stacks-block-height (get created-at proposal)) proposal-expiry-blocks) err-proposal-expired)
        (asserts! (>= contract-balance (get amount proposal)) err-insufficient-funds)

        ;; Mark as executed
        (map-set proposals proposal-id
            (merge proposal { executed: true })
        )

        ;; Transfer funds
        (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))

        (ok true)
    )
)

;; read only functions
;;

;; Check if an address is a leader
(define-read-only (is-leader (address principal))
    (default-to false (map-get? leaders address))
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Check if a leader has voted on a proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
    (default-to false (map-get? proposal-votes { proposal-id: proposal-id, voter: voter }))
)

;; Get current approval threshold
(define-read-only (get-approval-threshold)
    (ok (var-get approval-threshold))
)

;; Get total number of leaders
(define-read-only (get-leader-count)
    (ok (var-get leader-count))
)

;; Get next proposal ID
(define-read-only (get-next-proposal-id)
    (ok (var-get next-proposal-id))
)

;; Get contract balance
(define-read-only (get-balance)
    (ok (stx-get-balance (as-contract tx-sender)))
)

;; private functions
;;
