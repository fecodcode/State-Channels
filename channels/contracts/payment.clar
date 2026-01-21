;; Payment Channel Contract
;; Bidirectional payment channels with dispute resolution

(define-constant ERR-NOT-PARTICIPANT (err u100))
(define-constant ERR-CHANNEL-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-CLOSED (err u102))
(define-constant ERR-INVALID-NONCE (err u103))
(define-constant ERR-INSUFFICIENT-DEPOSIT (err u104))
(define-constant ERR-DISPUTE-ACTIVE (err u105))

(define-map channels
  { channel-id: uint }
  {
    party-a: principal,
    party-b: principal,
    deposit-a: uint,
    deposit-b: uint,
    nonce: uint,
    balance-a: uint,
    balance-b: uint,
    timeout: uint,
    closed: bool,
    dispute-deadline: (optional uint)
  }
)

(define-data-var next-channel-id uint u0)

(define-read-only (get-channel (channel-id uint))
  (map-get? channels { channel-id: channel-id })
)

(define-read-only (is-participant (channel-id uint) (user principal))
  (match (get-channel channel-id)
    channel (ok (or 
      (is-eq user (get party-a channel))
      (is-eq user (get party-b channel))
    ))
    ERR-CHANNEL-NOT-FOUND
  )
)

(define-public (open-channel
  (counterparty principal)
  (deposit uint)
  (timeout uint))
  (let
    (
      (channel-id (var-get next-channel-id))
    )
    (asserts! (> deposit u0) ERR-INSUFFICIENT-DEPOSIT)
    
    (map-set channels
      { channel-id: channel-id }
      {
        party-a: tx-sender,
        party-b: counterparty,
        deposit-a: deposit,
        deposit-b: u0,
        nonce: u0,
        balance-a: deposit,
        balance-b: u0,
        timeout: timeout,
        closed: false,
        dispute-deadline: none
      }
    )
    
    (var-set next-channel-id (+ channel-id u1))
    (ok channel-id)
  )
)

(define-public (fund-channel (channel-id uint) (deposit uint))
  (let
    (
      (channel (unwrap! (get-channel channel-id) ERR-CHANNEL-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get party-b channel)) ERR-NOT-PARTICIPANT)
    (asserts! (is-eq (get deposit-b channel) u0) ERR-ALREADY-CLOSED)
    
    (map-set channels
      { channel-id: channel-id }
      (merge channel {
        deposit-b: deposit,
        balance-b: deposit
      })
    )
    
    (ok true)
  )
)

(define-public (cooperative-close
  (channel-id uint)
  (final-balance-a uint)
  (final-balance-b uint))
  (let
    (
      (channel (unwrap! (get-channel channel-id) ERR-CHANNEL-NOT-FOUND))
    )
    (asserts! (unwrap-panic (is-participant channel-id tx-sender)) ERR-NOT-PARTICIPANT)
    (asserts! (not (get closed channel)) ERR-ALREADY-CLOSED)
    
    (map-set channels
      { channel-id: channel-id }
      (merge channel {
        balance-a: final-balance-a,
        balance-b: final-balance-b,
        closed: true
      })
    )
    
    (ok true)
  )
)

(define-public (initiate-close
  (channel-id uint)
  (nonce uint)
  (balance-a uint)
  (balance-b uint))
  (let
    (
      (channel (unwrap! (get-channel channel-id) ERR-CHANNEL-NOT-FOUND))
      (dispute-deadline (+ stacks-block-height (get timeout channel)))
    )
    (asserts! (unwrap-panic (is-participant channel-id tx-sender)) ERR-NOT-PARTICIPANT)
    (asserts! (not (get closed channel)) ERR-ALREADY-CLOSED)
    (asserts! (>= nonce (get nonce channel)) ERR-INVALID-NONCE)
    
    (map-set channels
      { channel-id: channel-id }
      (merge channel {
        nonce: nonce,
        balance-a: balance-a,
        balance-b: balance-b,
        dispute-deadline: (some dispute-deadline)
      })
    )
    
    (ok true)
  )
)

(define-public (challenge-close
  (channel-id uint)
  (nonce uint)
  (balance-a uint)
  (balance-b uint))
  (let
    (
      (channel (unwrap! (get-channel channel-id) ERR-CHANNEL-NOT-FOUND))
      (deadline (unwrap! (get dispute-deadline channel) ERR-DISPUTE-ACTIVE))
    )
    (asserts! (unwrap-panic (is-participant channel-id tx-sender)) ERR-NOT-PARTICIPANT)
    (asserts! (< stacks-block-height deadline) ERR-ALREADY-CLOSED)
    (asserts! (> nonce (get nonce channel)) ERR-INVALID-NONCE)
    
    (map-set channels
      { channel-id: channel-id }
      (merge channel {
        nonce: nonce,
        balance-a: balance-a,
        balance-b: balance-b
      })
    )
    
    (ok true)
  )
)

(define-public (finalize-close (channel-id uint))
  (let
    (
      (channel (unwrap! (get-channel channel-id) ERR-CHANNEL-NOT-FOUND))
      (deadline (unwrap! (get dispute-deadline channel) ERR-DISPUTE-ACTIVE))
    )
    (asserts! (>= stacks-block-height deadline) ERR-DISPUTE-ACTIVE)
    (asserts! (not (get closed channel)) ERR-ALREADY-CLOSED)
    
    (map-set channels
      { channel-id: channel-id }
      (merge channel { closed: true })
    )
    
    (ok true)
  )
)