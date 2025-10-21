;; title: UrbanPulse
;; version: 1.0.0
;; summary: Synthetic tracker for global city development, infrastructure spending, and urban tech adoption metrics
;; description: A decentralized system for tracking and analyzing urban development metrics across global cities

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-metric (err u105))

;; data vars
;;
(define-data-var total-cities uint u0)
(define-data-var total-infrastructure-spending uint u0)
(define-data-var data-providers-count uint u0)

;; data maps
;;

;; City registry - stores basic city information
(define-map cities
    { city-id: uint }
    {
        name: (string-ascii 50),
        country: (string-ascii 50),
        population: uint,
        registered-by: principal,
        registered-at: uint,
        is-active: bool
    }
)

;; Infrastructure spending tracking
(define-map infrastructure-spending
    { city-id: uint, year: uint }
    {
        total-spending: uint,
        transportation: uint,
        energy: uint,
        water: uint,
        telecommunications: uint,
        updated-by: principal,
        updated-at: uint
    }
)

;; Urban tech adoption metrics
(define-map tech-adoption
    { city-id: uint, year: uint }
    {
        smart-grid-coverage: uint, ;; percentage (0-100)
        iot-devices-per-capita: uint, ;; devices per 1000 people
        digital-services-adoption: uint, ;; percentage (0-100)
        renewable-energy-percentage: uint, ;; percentage (0-100)
        public-wifi-coverage: uint, ;; percentage (0-100)
        updated-by: principal,
        updated-at: uint
    }
)

;; Development indicators
(define-map development-indicators
    { city-id: uint, year: uint }
    {
        gdp-per-capita: uint,
        infrastructure-quality-index: uint, ;; 0-100
        sustainability-score: uint, ;; 0-100
        innovation-index: uint, ;; 0-100
        updated-by: principal,
        updated-at: uint
    }
)

;; Authorized data providers
(define-map data-providers
    { provider: principal }
    {
        organization: (string-ascii 100),
        is-active: bool,
        cities-count: uint,
        authorized-by: principal,
        authorized-at: uint
    }
)

;; City name to ID mapping for easy lookup
(define-map city-name-index
    { name: (string-ascii 50), country: (string-ascii 50) }
    { city-id: uint }
)

;; public functions
;;

;; Register a new city
(define-public (register-city (city-id uint) (name (string-ascii 50)) (country (string-ascii 50)) (population uint))
    (let
        (
            (existing-city (map-get? cities { city-id: city-id }))
            (existing-name (map-get? city-name-index { name: name, country: country }))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none existing-city) err-already-exists)
        (asserts! (is-none existing-name) err-already-exists)
        (asserts! (> population u0) err-invalid-amount)

        (map-set cities
            { city-id: city-id }
            {
                name: name,
                country: country,
                population: population,
                registered-by: tx-sender,
                registered-at: block-height,
                is-active: true
            }
        )

        (map-set city-name-index
            { name: name, country: country }
            { city-id: city-id }
        )

        (var-set total-cities (+ (var-get total-cities) u1))
        (ok city-id)
    )
)

;; Update infrastructure spending data
(define-public (update-infrastructure-spending
    (city-id uint)
    (year uint)
    (transportation uint)
    (energy uint)
    (water uint)
    (telecommunications uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-not-found))
            (provider (map-get? data-providers { provider: tx-sender }))
            (total (+ (+ transportation energy) (+ water telecommunications)))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-some provider)) err-unauthorized)
        (asserts! (get is-active city) err-not-found)

        (map-set infrastructure-spending
            { city-id: city-id, year: year }
            {
                total-spending: total,
                transportation: transportation,
                energy: energy,
                water: water,
                telecommunications: telecommunications,
                updated-by: tx-sender,
                updated-at: block-height
            }
        )

        (var-set total-infrastructure-spending (+ (var-get total-infrastructure-spending) total))
        (ok total)
    )
)

;; Update tech adoption metrics
(define-public (update-tech-adoption
    (city-id uint)
    (year uint)
    (smart-grid uint)
    (iot-devices uint)
    (digital-services uint)
    (renewable-energy uint)
    (public-wifi uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-not-found))
            (provider (map-get? data-providers { provider: tx-sender }))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-some provider)) err-unauthorized)
        (asserts! (get is-active city) err-not-found)
        (asserts! (<= smart-grid u100) err-invalid-metric)
        (asserts! (<= digital-services u100) err-invalid-metric)
        (asserts! (<= renewable-energy u100) err-invalid-metric)
        (asserts! (<= public-wifi u100) err-invalid-metric)

        (map-set tech-adoption
            { city-id: city-id, year: year }
            {
                smart-grid-coverage: smart-grid,
                iot-devices-per-capita: iot-devices,
                digital-services-adoption: digital-services,
                renewable-energy-percentage: renewable-energy,
                public-wifi-coverage: public-wifi,
                updated-by: tx-sender,
                updated-at: block-height
            }
        )

        (ok true)
    )
)

;; Update development indicators
(define-public (update-development-indicators
    (city-id uint)
    (year uint)
    (gdp-per-capita uint)
    (infrastructure-quality uint)
    (sustainability uint)
    (innovation uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-not-found))
            (provider (map-get? data-providers { provider: tx-sender }))
        )
        (asserts! (or (is-eq tx-sender contract-owner) (is-some provider)) err-unauthorized)
        (asserts! (get is-active city) err-not-found)
        (asserts! (<= infrastructure-quality u100) err-invalid-metric)
        (asserts! (<= sustainability u100) err-invalid-metric)
        (asserts! (<= innovation u100) err-invalid-metric)

        (map-set development-indicators
            { city-id: city-id, year: year }
            {
                gdp-per-capita: gdp-per-capita,
                infrastructure-quality-index: infrastructure-quality,
                sustainability-score: sustainability,
                innovation-index: innovation,
                updated-by: tx-sender,
                updated-at: block-height
            }
        )

        (ok true)
    )
)

;; Authorize a data provider
(define-public (authorize-data-provider (provider principal) (organization (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? data-providers { provider: provider })) err-already-exists)

        (map-set data-providers
            { provider: provider }
            {
                organization: organization,
                is-active: true,
                cities-count: u0,
                authorized-by: tx-sender,
                authorized-at: block-height
            }
        )

        (var-set data-providers-count (+ (var-get data-providers-count) u1))
        (ok true)
    )
)

;; Revoke data provider access
(define-public (revoke-data-provider (provider principal))
    (let
        (
            (provider-data (unwrap! (map-get? data-providers { provider: provider }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set data-providers
            { provider: provider }
            (merge provider-data { is-active: false })
        )

        (ok true)
    )
)

;; Deactivate a city
(define-public (deactivate-city (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set cities
            { city-id: city-id }
            (merge city { is-active: false })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get city information
(define-read-only (get-city (city-id uint))
    (ok (map-get? cities { city-id: city-id }))
)

;; Get city ID by name and country
(define-read-only (get-city-id (name (string-ascii 50)) (country (string-ascii 50)))
    (ok (map-get? city-name-index { name: name, country: country }))
)

;; Get infrastructure spending for a city and year
(define-read-only (get-infrastructure-spending (city-id uint) (year uint))
    (ok (map-get? infrastructure-spending { city-id: city-id, year: year }))
)

;; Get tech adoption metrics for a city and year
(define-read-only (get-tech-adoption (city-id uint) (year uint))
    (ok (map-get? tech-adoption { city-id: city-id, year: year }))
)

;; Get development indicators for a city and year
(define-read-only (get-development-indicators (city-id uint) (year uint))
    (ok (map-get? development-indicators { city-id: city-id, year: year }))
)

;; Get data provider information
(define-read-only (get-data-provider (provider principal))
    (ok (map-get? data-providers { provider: provider }))
)

;; Get total number of cities
(define-read-only (get-total-cities)
    (ok (var-get total-cities))
)

;; Get total infrastructure spending
(define-read-only (get-total-infrastructure-spending)
    (ok (var-get total-infrastructure-spending))
)

;; Get total number of data providers
(define-read-only (get-data-providers-count)
    (ok (var-get data-providers-count))
)

;; Check if an address is an authorized data provider
(define-read-only (is-authorized-provider (provider principal))
    (match (map-get? data-providers { provider: provider })
        provider-data (ok (get is-active provider-data))
        (ok false)
    )
)

;; private functions
;;
