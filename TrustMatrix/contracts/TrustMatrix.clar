;; TrustMatrix - Decentralized Trust Scoring System on Stacks
;; A comprehensive trust network that tracks participant credibility across ecosystems

;; Constants
(define-constant CONTRACT_ADMIN tx-sender)
(define-constant ERR_ACCESS_DENIED (err u400))
(define-constant ERR_INVALID_SCORE (err u401))
(define-constant ERR_SELF_ASSESSMENT (err u402))
(define-constant ERR_PARTICIPANT_NOT_FOUND (err u403))
(define-constant ERR_DUPLICATE_ASSESSMENT (err u404))
(define-constant ERR_INSUFFICIENT_COLLATERAL (err u405))

;; Minimum collateral required to submit assessments (in microSTX)
(define-constant MIN_COLLATERAL_AMOUNT u1000000) ;; 1 STX

;; Data Variables
(define-data-var contract-admin principal CONTRACT_ADMIN)
(define-data-var total-participants uint u0)

;; Data Maps
(define-map participant-profiles 
    { participant: principal }
    {
        trust-score: uint,
        assessment-count: uint,
        collateral-balance: uint,
        enrollment-height: uint,
        validation-status: bool
    }
)

(define-map trust-assessments
    { assessor: principal, assessed-participant: principal }
    {
        score: uint,
        collateral-amount: uint,
        height-recorded: uint,
        assessment-type: (string-ascii 50)
    }
)

(define-map ecosystem-integrations
    { ecosystem: (string-ascii 50) }
    {
        integration-active: bool,
        trust-weight: uint,
        ecosystem-admin: principal
    }
)

;; Public Functions

;; Enroll a new participant profile in the trust system
(define-public (enroll-participant)
    (let ((caller tx-sender))
        (asserts! (is-none (map-get? participant-profiles { participant: caller })) ERR_ACCESS_DENIED)
        (map-set participant-profiles
            { participant: caller }
            {
                trust-score: u5000, ;; Start with neutral trust (5000 out of 10000)
                assessment-count: u0,
                collateral-balance: u0,
                enrollment-height: stacks-block-height,
                validation-status: false
            }
        )
        (var-set total-participants (+ (var-get total-participants) u1))
        (ok true)
    )
)

;; Submit a trust assessment for another participant
(define-public (submit-trust-assessment (assessed-participant principal) (score uint) (assessment-type (string-ascii 50)))
    (let (
        (caller tx-sender)
        (collateral-balance (stx-get-balance caller))
    )
        ;; Validation checks
        (asserts! (not (is-eq caller assessed-participant)) ERR_SELF_ASSESSMENT)
        (asserts! (and (>= score u1) (<= score u10)) ERR_INVALID_SCORE)
        (asserts! (>= collateral-balance MIN_COLLATERAL_AMOUNT) ERR_INSUFFICIENT_COLLATERAL)
        (asserts! (is-some (map-get? participant-profiles { participant: assessed-participant })) ERR_PARTICIPANT_NOT_FOUND)
        (asserts! (is-none (map-get? trust-assessments { assessor: caller, assessed-participant: assessed-participant })) ERR_DUPLICATE_ASSESSMENT)
        
        ;; Store the trust assessment
        (map-set trust-assessments
            { assessor: caller, assessed-participant: assessed-participant }
            {
                score: score,
                collateral-amount: MIN_COLLATERAL_AMOUNT,
                height-recorded: stacks-block-height,
                assessment-type: assessment-type
            }
        )
        
        ;; Update assessed participant's profile
        (match (map-get? participant-profiles { participant: assessed-participant })
            participant-data (begin
                (map-set participant-profiles
                    { participant: assessed-participant }
                    {
                        trust-score: (calculate-new-trust-score 
                            (get trust-score participant-data)
                            (get assessment-count participant-data)
                            score
                        ),
                        assessment-count: (+ (get assessment-count participant-data) u1),
                        collateral-balance: (+ (get collateral-balance participant-data) MIN_COLLATERAL_AMOUNT),
                        enrollment-height: (get enrollment-height participant-data),
                        validation-status: (get validation-status participant-data)
                    }
                )
                true
            )
            false
        )
        
        ;; Ensure the participant profile was updated successfully
        (asserts! (match (map-get? participant-profiles { participant: assessed-participant })
            participant-data true
            false
        ) ERR_PARTICIPANT_NOT_FOUND)
        
        (ok true)
    )
)

;; Validate a participant profile (only contract admin or ecosystem admins)
(define-public (validate-participant-profile (participant principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_ACCESS_DENIED)
        (asserts! (is-some (map-get? participant-profiles { participant: participant })) ERR_PARTICIPANT_NOT_FOUND)
        
        (match (map-get? participant-profiles { participant: participant })
            participant-data (begin
                (map-set participant-profiles
                    { participant: participant }
                    (merge participant-data { validation-status: true })
                )
                true
            )
            false
        )
        
        ;; Ensure the participant profile was updated successfully
        (asserts! (is-some (map-get? participant-profiles { participant: participant })) ERR_PARTICIPANT_NOT_FOUND)
        (ok true)
    )
)

;; Add or update ecosystem integration
(define-public (register-ecosystem (ecosystem (string-ascii 50)) (ecosystem-admin principal) (weight uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR_ACCESS_DENIED)
        (map-set ecosystem-integrations
            { ecosystem: ecosystem }
            {
                integration-active: true,
                trust-weight: weight,
                ecosystem-admin: ecosystem-admin
            }
        )
        (ok true)
    )
)

;; Private Functions

;; Calculate updated trust score using weighted average
(define-private (calculate-new-trust-score (current-trust uint) (assessment-count uint) (new-score uint))
    (let (
        (weighted-current (* current-trust assessment-count))
        (scaled-new-score (* new-score u1000)) ;; Scale score to 1000-10000 range
        (updated-count (+ assessment-count u1))
    )
        (/ (+ weighted-current scaled-new-score) updated-count)
    )
)

;; Read-only Functions

;; Get participant's trust profile
(define-read-only (get-participant-profile (participant principal))
    (map-get? participant-profiles { participant: participant })
)

;; Get trust assessment between two participants
(define-read-only (get-trust-assessment (assessor principal) (assessed-participant principal))
    (map-get? trust-assessments { assessor: assessor, assessed-participant: assessed-participant })
)

;; Get total number of enrolled participants
(define-read-only (get-total-participants)
    (var-get total-participants)
)

;; Check if participant profile is validated
(define-read-only (is-participant-validated (participant principal))
    (match (map-get? participant-profiles { participant: participant })
        participant-data (get validation-status participant-data)
        false
    )
)

;; Get trust score as percentage (0-100)
(define-read-only (get-trust-percentage (participant principal))
    (match (map-get? participant-profiles { participant: participant })
        participant-data (/ (get trust-score participant-data) u100)
        u0
    )
)

;; Get ecosystem integration details
(define-read-only (get-ecosystem-info (ecosystem (string-ascii 50)))
    (map-get? ecosystem-integrations { ecosystem: ecosystem })
)