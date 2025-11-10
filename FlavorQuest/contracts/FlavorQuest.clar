;; FlavorQuest Arena
;; A culinary battleground where chefs compete with secret recipes and earn gourmet rewards

;; ===========================================
;; CULINARY CONSTANTS
;; ===========================================

(define-constant head-chef tx-sender)
(define-constant err-head-chef-only (err u100))
(define-constant err-dish-not-found (err u101))
(define-constant err-already-cooked (err u102))
(define-constant err-competition-closed (err u103))
(define-constant err-insufficient-ingredients (err u104))
(define-constant err-competition-not-closed (err u105))
(define-constant err-invalid-dish (err u106))
(define-constant err-no-prize-available (err u107))
(define-constant err-invalid-recipe (err u400))
(define-constant err-invalid-ingredient-list (err u401))
(define-constant err-invalid-time-limit (err u402))
(define-constant err-empty-ingredient-list (err u403))
(define-constant err-already-judged (err u404))
(define-constant err-dish-already-scored (err u405))
(define-constant err-invalid-entry-cost (err u406))
(define-constant err-insufficient-kitchen-vault (err u407))

;; ===========================================
;; CULINARY VARIABLES
;; ===========================================

(define-data-var next-dish-id uint u1)
(define-data-var kitchen-entry-cost uint u1000000)
(define-data-var kitchen-vault uint u0)

;; ===========================================
;; CULINARY MAPS
;; ===========================================

(define-map cooking-competitions 
  { dish-id: uint }
  {
    dish-description: (string-ascii 200),
    secret-ingredient-list: (string-ascii 100),
    chef-organizer: principal,
    prep-start: uint,
    service-time: uint,
    prize-pot: uint,
    competing-chefs: uint,
    winning-chefs: uint,
    is-closed: bool,
    is-judged: bool
  }
)

(define-map chef-recipes
  { dish-id: uint, chef: principal }
  { 
    ingredient-submission: (string-ascii 100),
    cooked-at: uint,
    is-winning: (optional bool),
    prize-collected: bool
  }
)

(define-map competition-victors
  { dish-id: uint }
  { 
    winning-chefs-list: (list 100 principal),
    prize-per-chef: uint
  }
)

(define-map chef-portfolios
  { chef: principal }
  {
    competitions-entered: uint,
    competitions-won: uint,
    total-prizes: uint,
    winning-streak: uint,
    best-streak: uint
  }
)

;; ===========================================
;; CULINARY READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-cooking-competition (dish-id uint))
  (map-get? cooking-competitions { dish-id: dish-id })
)

(define-read-only (get-competition-info (dish-id uint))
  (match (get-cooking-competition dish-id)
    comp-info (some {
      dish-description: (get dish-description comp-info),
      chef-organizer: (get chef-organizer comp-info),
      service-time: (get service-time comp-info),
      prize-pot: (get prize-pot comp-info),
      competing-chefs: (get competing-chefs comp-info),
      is-closed: (get is-closed comp-info)
    })
    none
  )
)

(define-read-only (get-chef-recipe (dish-id uint) (chef principal))
  (map-get? chef-recipes { dish-id: dish-id, chef: chef })
)

(define-read-only (get-competition-victors (dish-id uint))
  (map-get? competition-victors { dish-id: dish-id })
)

(define-read-only (get-chef-portfolio (chef principal))
  (default-to 
    { competitions-entered: u0, competitions-won: u0, total-prizes: u0, winning-streak: u0, best-streak: u0 }
    (map-get? chef-portfolios { chef: chef })
  )
)

(define-read-only (get-current-dish-id)
  (- (var-get next-dish-id) u1)
)

(define-read-only (get-next-dish-id)
  (var-get next-dish-id)
)

(define-read-only (get-kitchen-entry-cost)
  (var-get kitchen-entry-cost)
)

(define-read-only (get-kitchen-vault)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-competition-active (dish-id uint))
  (match (get-cooking-competition dish-id)
    comp-info (and 
      (>= block-height (get prep-start comp-info))
      (< block-height (get service-time comp-info))
      (not (get is-closed comp-info))
    )
    false
  )
)

(define-read-only (can-collect-prize (dish-id uint) (chef principal))
  (match (get-chef-recipe dish-id chef)
    recipe-info (and
      (is-some (get is-winning recipe-info))
      (is-eq (unwrap-panic (get is-winning recipe-info)) true)
      (not (get prize-collected recipe-info))
    )
    false
  )
)

;; ===========================================
;; CULINARY PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-chef-portfolio (chef principal) (won bool) (prizes uint))
  (let ((current-portfolio (get-chef-portfolio chef)))
    (let ((new-streak (if won (+ (get winning-streak current-portfolio) u1) u0)))
      (map-set chef-portfolios
        { chef: chef }
        {
          competitions-entered: (+ (get competitions-entered current-portfolio) u1),
          competitions-won: (if won (+ (get competitions-won current-portfolio) u1) (get competitions-won current-portfolio)),
          total-prizes: (+ (get total-prizes current-portfolio) prizes),
          winning-streak: new-streak,
          best-streak: (if (> new-streak (get best-streak current-portfolio)) 
                           new-streak 
                           (get best-streak current-portfolio))
        }
      )
    )
  )
)

(define-private (finalize-victors (dish-id uint))
  (match (get-cooking-competition dish-id)
    comp-info (begin
      (map-set cooking-competitions
        { dish-id: dish-id }
        (merge comp-info { is-judged: true })
      )
      true
    )
    false
  )
)

(define-private (ingredients-match (list1 (string-ascii 100)) (list2 (string-ascii 100)))
  (is-eq list1 list2)
)

;; ===========================================
;; CULINARY PUBLIC FUNCTIONS
;; ===========================================

(define-public (organize-competition (dish-description (string-ascii 200)) (secret-ingredient-list (string-ascii 100)) (cooking-blocks uint))
  (let ((dish-id (var-get next-dish-id)))
    (asserts! (> cooking-blocks u0) err-invalid-time-limit)
    (asserts! (> (len dish-description) u0) err-invalid-recipe)
    (asserts! (> (len secret-ingredient-list) u0) err-invalid-ingredient-list)
    
    (try! (stx-transfer? (var-get kitchen-entry-cost) tx-sender (as-contract tx-sender)))
    
    (map-set cooking-competitions
      { dish-id: dish-id }
      {
        dish-description: dish-description,
        secret-ingredient-list: secret-ingredient-list,
        chef-organizer: tx-sender,
        prep-start: block-height,
        service-time: (+ block-height cooking-blocks),
        prize-pot: (var-get kitchen-entry-cost),
        competing-chefs: u0,
        winning-chefs: u0,
        is-closed: false,
        is-judged: false
      }
    )
    
    (var-set next-dish-id (+ dish-id u1))
    
    (ok dish-id)
  )
)

(define-public (submit-recipe (dish-id uint) (ingredient-submission (string-ascii 100)))
  (let ((comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found)))
    (asserts! (is-competition-active dish-id) err-competition-closed)
    (asserts! (is-none (get-chef-recipe dish-id tx-sender)) err-already-cooked)
    (asserts! (> (len ingredient-submission) u0) err-empty-ingredient-list)
    
    (try! (stx-transfer? (var-get kitchen-entry-cost) tx-sender (as-contract tx-sender)))
    
    (map-set cooking-competitions
      { dish-id: dish-id }
      (merge comp-info { 
        prize-pot: (+ (get prize-pot comp-info) (var-get kitchen-entry-cost)),
        competing-chefs: (+ (get competing-chefs comp-info) u1)
      })
    )
    
    (map-set chef-recipes
      { dish-id: dish-id, chef: tx-sender }
      { 
        ingredient-submission: ingredient-submission, 
        cooked-at: block-height,
        is-winning: none,
        prize-collected: false
      }
    )
    
    (ok true)
  )
)

(define-public (close-competition (dish-id uint))
  (let ((comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found)))
    (asserts! (>= block-height (get service-time comp-info)) err-competition-not-closed)
    (asserts! (not (get is-closed comp-info)) err-competition-closed)
    
    (map-set cooking-competitions
      { dish-id: dish-id }
      (merge comp-info { is-closed: true })
    )
    
    (finalize-victors dish-id)
    
    (ok true)
  )
)

(define-public (judge-competition (dish-id uint))
  (let ((comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found)))
    (asserts! (get is-closed comp-info) err-competition-not-closed)
    (asserts! (not (get is-judged comp-info)) err-already-judged)
    
    (map-set cooking-competitions
      { dish-id: dish-id }
      (merge comp-info { is-judged: true })
    )
    
    (ok true)
  )
)

(define-public (score-dish (dish-id uint) (chef principal))
  (let (
    (comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found))
    (recipe-info (unwrap! (get-chef-recipe dish-id chef) err-dish-not-found))
  )
    (asserts! (get is-closed comp-info) err-competition-not-closed)
    (asserts! (is-none (get is-winning recipe-info)) err-dish-already-scored)
    
    (let ((is-winning (ingredients-match (get ingredient-submission recipe-info) (get secret-ingredient-list comp-info))))
      (map-set chef-recipes
        { dish-id: dish-id, chef: chef }
        (merge recipe-info { is-winning: (some is-winning) })
      )
      
      (update-chef-portfolio chef is-winning u0)
      
      (ok is-winning)
    )
  )
)

(define-public (collect-prize (dish-id uint))
  (let (
    (comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found))
    (recipe-info (unwrap! (get-chef-recipe dish-id tx-sender) err-dish-not-found))
  )
    (asserts! (get is-judged comp-info) err-competition-not-closed)
    (asserts! (can-collect-prize dish-id tx-sender) err-no-prize-available)
    
    (let (
      (total-pot (get prize-pot comp-info))
      (chefs (get competing-chefs comp-info))
      (prize-amount (if (> chefs u0) (/ total-pot u2) u0))
    )
      
      (try! (as-contract (stx-transfer? prize-amount tx-sender tx-sender)))
      
      (map-set chef-recipes
        { dish-id: dish-id, chef: tx-sender }
        (merge recipe-info { prize-collected: true })
      )
      
      (let ((current-portfolio (get-chef-portfolio tx-sender)))
        (map-set chef-portfolios
          { chef: tx-sender }
          (merge current-portfolio { 
            total-prizes: (+ (get total-prizes current-portfolio) prize-amount) 
          })
        )
      )
      
      (ok prize-amount)
    )
  )
)

;; ===========================================
;; HEAD CHEF FUNCTIONS
;; ===========================================

(define-public (set-kitchen-entry-cost (new-cost uint))
  (begin
    (asserts! (is-eq tx-sender head-chef) err-head-chef-only)
    (asserts! (> new-cost u0) err-invalid-entry-cost)
    (var-set kitchen-entry-cost new-cost)
    (ok true)
  )
)

(define-public (emergency-close-competition (dish-id uint))
  (begin
    (asserts! (is-eq tx-sender head-chef) err-head-chef-only)
    (let ((comp-info (unwrap! (get-cooking-competition dish-id) err-dish-not-found)))
      (map-set cooking-competitions
        { dish-id: dish-id }
        (merge comp-info { is-closed: true, is-judged: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-kitchen-vault (amount uint))
  (begin
    (asserts! (is-eq tx-sender head-chef) err-head-chef-only)
    (let ((current-vault (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-vault) err-insufficient-kitchen-vault)
      (try! (as-contract (stx-transfer? amount tx-sender head-chef)))
      (ok amount)
    )
  )
)