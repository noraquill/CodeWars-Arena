;; Code Wars Arena - Programming Competition Platform
;; A smart contract for hosting coding challenges with bounties

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-challenge-closed (err u105))
(define-constant err-already-solved (err u106))

;; Data Variables
(define-data-var challenge-nonce uint u0)
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee

;; Data Maps
(define-map challenges
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    difficulty: (string-ascii 20),
    bounty: uint,
    test-cases-hash: (buff 32),
    is-active: bool,
    winner: (optional principal),
    created-at: uint
  }
)

(define-map submissions
  {challenge-id: uint, solver: principal}
  {
    solution-hash: (buff 32),
    is-verified: bool,
    submitted-at: uint,
    verification-result: bool
  }
)

(define-map user-stats
  principal
  {
    challenges-created: uint,
    challenges-solved: uint,
    total-earned: uint
  }
)

;; Private Functions
(define-private (get-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percent)) u100)
)

;; Read-Only Functions
(define-read-only (get-challenge (challenge-id uint))
  (map-get? challenges challenge-id)
)

(define-read-only (get-submission (challenge-id uint) (solver principal))
  (map-get? submissions {challenge-id: challenge-id, solver: solver})
)

(define-read-only (get-user-stats (user principal))
  (default-to 
    {challenges-created: u0, challenges-solved: u0, total-earned: u0}
    (map-get? user-stats user)
  )
)

(define-read-only (get-next-challenge-id)
  (var-get challenge-nonce)
)

;; Public Functions

;; Create a new coding challenge
(define-public (create-challenge 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (difficulty (string-ascii 20))
  (test-cases-hash (buff 32))
  (bounty uint)
)
  (let
    (
      (challenge-id (var-get challenge-nonce))
      (user-stat (get-user-stats tx-sender))
    )
    (try! (stx-transfer? bounty tx-sender (as-contract tx-sender)))
    
    (map-set challenges challenge-id {
      creator: tx-sender,
      title: title,
      description: description,
      difficulty: difficulty,
      bounty: bounty,
      test-cases-hash: test-cases-hash,
      is-active: true,
      winner: none,
      created-at: stacks-block-height
    })
    
    (map-set user-stats tx-sender {
      challenges-created: (+ (get challenges-created user-stat) u1),
      challenges-solved: (get challenges-solved user-stat),
      total-earned: (get total-earned user-stat)
    })
    
    (var-set challenge-nonce (+ challenge-id u1))
    (ok challenge-id)
  )
)

;; Submit a solution to a challenge
(define-public (submit-solution (challenge-id uint) (solution-hash (buff 32)))
  (let
    (
      (challenge (unwrap! (get-challenge challenge-id) err-not-found))
    )
    (asserts! (get is-active challenge) err-challenge-closed)
    (asserts! (is-none (get winner challenge)) err-already-solved)
    
    (ok (map-set submissions 
      {challenge-id: challenge-id, solver: tx-sender}
      {
        solution-hash: solution-hash,
        is-verified: false,
        submitted-at: stacks-block-height,
        verification-result: false
      }
    ))
  )
)

;; Verify and accept a solution (called by challenge creator or contract owner)
(define-public (verify-solution (challenge-id uint) (solver principal) (is-correct bool))
  (let
    (
      (challenge (unwrap! (get-challenge challenge-id) err-not-found))
      (submission (unwrap! (get-submission challenge-id solver) err-not-found))
      (user-stat (get-user-stats solver))
    )
    (asserts! 
      (or (is-eq tx-sender (get creator challenge)) (is-eq tx-sender contract-owner))
      err-unauthorized
    )
    (asserts! (get is-active challenge) err-challenge-closed)
    (asserts! (is-none (get winner challenge)) err-already-solved)
    
    (map-set submissions 
      {challenge-id: challenge-id, solver: solver}
      (merge submission {is-verified: true, verification-result: is-correct})
    )
    
    (if is-correct
      (begin
        (let
          (
            (bounty (get bounty challenge))
            (platform-fee (get-platform-fee bounty))
            (winner-prize (- bounty platform-fee))
          )
          (try! (as-contract (stx-transfer? winner-prize tx-sender solver)))
          (try! (as-contract (stx-transfer? platform-fee tx-sender contract-owner)))
          
          (map-set challenges challenge-id
            (merge challenge {is-active: false, winner: (some solver)})
          )
          
          (map-set user-stats solver {
            challenges-created: (get challenges-created user-stat),
            challenges-solved: (+ (get challenges-solved user-stat) u1),
            total-earned: (+ (get total-earned user-stat) winner-prize)
          })
          
          (ok true)
        )
      )
      (ok false)
    )
  )
)

;; Cancel a challenge and refund bounty (only by creator if no winner)
(define-public (cancel-challenge (challenge-id uint))
  (let
    (
      (challenge (unwrap! (get-challenge challenge-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator challenge)) err-unauthorized)
    (asserts! (get is-active challenge) err-challenge-closed)
    (asserts! (is-none (get winner challenge)) err-already-solved)
    
    (try! (as-contract (stx-transfer? (get bounty challenge) tx-sender (get creator challenge))))
    
    (ok (map-set challenges challenge-id
      (merge challenge {is-active: false})
    ))
  )
)

;; Update platform fee (owner only)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) (err u107)) ;; Max 20% fee
    (ok (var-set platform-fee-percent new-fee))
  )
)