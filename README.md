# UrbanPulse

A decentralized smart contract system for tracking and analyzing urban development metrics across global cities on the Stacks blockchain.

## Overview

UrbanPulse is a synthetic tracker designed to monitor global city development, infrastructure spending, and urban technology adoption metrics. Built on Stacks using Clarity smart contracts, it provides a transparent and immutable platform for collecting, storing, and analyzing urban development data from cities worldwide.

## Features

- **City Registry Management**: Register and manage global cities with demographic information
- **Infrastructure Spending Tracking**: Monitor infrastructure investments across multiple sectors (transportation, energy, water, telecommunications)
- **Urban Tech Adoption Metrics**: Track smart city technology adoption including smart grids, IoT devices, digital services, renewable energy, and public WiFi
- **Development Indicators**: Record and analyze economic and quality metrics including GDP per capita, infrastructure quality, sustainability scores, and innovation indices
- **Authorized Data Provider System**: Manage trusted data providers with granular access control
- **Comprehensive Query Interface**: Read-only functions for retrieving city data, spending records, and metrics
- **Owner-Controlled Governance**: Contract owner maintains control over city registration and data provider authorization

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Development Framework**: Clarinet

### Data Structures

The contract utilizes the following data maps:

1. **cities**: City registry with name, country, population, and status
2. **infrastructure-spending**: Annual infrastructure spending by sector
3. **tech-adoption**: Urban technology adoption metrics by year
4. **development-indicators**: Economic and development indices
5. **data-providers**: Authorized organizations for data submission
6. **city-name-index**: Name-to-ID mapping for efficient lookups

### Error Codes

- `u100`: Owner-only operation
- `u101`: Record not found
- `u102`: Record already exists
- `u103`: Invalid amount
- `u104`: Unauthorized access
- `u105`: Invalid metric value

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v14 or higher (optional, for testing)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd UrbanPulse
```

2. Navigate to the contract directory:
```bash
cd UrbanPulse_contract
```

3. Install dependencies (if using npm for testing):
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a City

Only the contract owner can register new cities:

```clarity
(contract-call? .UrbanPulse register-city
    u1
    "New York"
    "United States"
    u8336817)
```

### Authorizing a Data Provider

Contract owner authorizes organizations to submit data:

```clarity
(contract-call? .UrbanPulse authorize-data-provider
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    "Global Urban Research Institute")
```

### Updating Infrastructure Spending

Authorized providers or owner can update spending data:

```clarity
(contract-call? .UrbanPulse update-infrastructure-spending
    u1           ;; city-id
    u2024        ;; year
    u50000000    ;; transportation
    u30000000    ;; energy
    u20000000    ;; water
    u15000000)   ;; telecommunications
```

### Updating Tech Adoption Metrics

Track urban technology deployment and adoption:

```clarity
(contract-call? .UrbanPulse update-tech-adoption
    u1      ;; city-id
    u2024   ;; year
    u75     ;; smart-grid-coverage (percentage)
    u450    ;; iot-devices-per-capita (per 1000 people)
    u82     ;; digital-services-adoption (percentage)
    u65     ;; renewable-energy-percentage
    u88)    ;; public-wifi-coverage (percentage)
```

### Updating Development Indicators

Record economic and quality metrics:

```clarity
(contract-call? .UrbanPulse update-development-indicators
    u1       ;; city-id
    u2024    ;; year
    u75000   ;; gdp-per-capita
    u85      ;; infrastructure-quality-index (0-100)
    u78      ;; sustainability-score (0-100)
    u82)     ;; innovation-index (0-100)
```

### Querying City Information

Read-only functions for data retrieval:

```clarity
;; Get city details
(contract-call? .UrbanPulse get-city u1)

;; Get city ID by name
(contract-call? .UrbanPulse get-city-id "New York" "United States")

;; Get infrastructure spending
(contract-call? .UrbanPulse get-infrastructure-spending u1 u2024)

;; Get tech adoption metrics
(contract-call? .UrbanPulse get-tech-adoption u1 u2024)

;; Get development indicators
(contract-call? .UrbanPulse get-development-indicators u1 u2024)

;; Check if provider is authorized
(contract-call? .UrbanPulse is-authorized-provider 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get statistics
(contract-call? .UrbanPulse get-total-cities)
(contract-call? .UrbanPulse get-total-infrastructure-spending)
(contract-call? .UrbanPulse get-data-providers-count)
```

## Contract Functions Documentation

### Public Functions

#### register-city
Registers a new city in the system (owner only).

**Parameters:**
- `city-id` (uint): Unique identifier for the city
- `name` (string-ascii 50): City name
- `country` (string-ascii 50): Country name
- `population` (uint): City population

**Returns:** `(ok city-id)` on success

**Access:** Contract owner only

---

#### update-infrastructure-spending
Updates infrastructure spending data for a city and year.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year of spending
- `transportation` (uint): Transportation infrastructure spending
- `energy` (uint): Energy infrastructure spending
- `water` (uint): Water infrastructure spending
- `telecommunications` (uint): Telecommunications infrastructure spending

**Returns:** `(ok total-spending)` on success

**Access:** Contract owner or authorized data providers

---

#### update-tech-adoption
Updates urban technology adoption metrics.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year of metrics
- `smart-grid` (uint): Smart grid coverage percentage (0-100)
- `iot-devices` (uint): IoT devices per 1000 people
- `digital-services` (uint): Digital services adoption percentage (0-100)
- `renewable-energy` (uint): Renewable energy percentage (0-100)
- `public-wifi` (uint): Public WiFi coverage percentage (0-100)

**Returns:** `(ok true)` on success

**Access:** Contract owner or authorized data providers

---

#### update-development-indicators
Updates economic and development indicators.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year of indicators
- `gdp-per-capita` (uint): GDP per capita
- `infrastructure-quality` (uint): Infrastructure quality index (0-100)
- `sustainability` (uint): Sustainability score (0-100)
- `innovation` (uint): Innovation index (0-100)

**Returns:** `(ok true)` on success

**Access:** Contract owner or authorized data providers

---

#### authorize-data-provider
Authorizes an organization to submit data.

**Parameters:**
- `provider` (principal): Provider's Stacks address
- `organization` (string-ascii 100): Organization name

**Returns:** `(ok true)` on success

**Access:** Contract owner only

---

#### revoke-data-provider
Revokes data provider authorization.

**Parameters:**
- `provider` (principal): Provider's Stacks address

**Returns:** `(ok true)` on success

**Access:** Contract owner only

---

#### deactivate-city
Deactivates a city from the system.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(ok true)` on success

**Access:** Contract owner only

---

### Read-Only Functions

#### get-city
Retrieves city information.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** City data or none

---

#### get-city-id
Gets city ID by name and country.

**Parameters:**
- `name` (string-ascii 50): City name
- `country` (string-ascii 50): Country name

**Returns:** City ID or none

---

#### get-infrastructure-spending
Retrieves infrastructure spending data.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year

**Returns:** Spending data or none

---

#### get-tech-adoption
Retrieves tech adoption metrics.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year

**Returns:** Tech adoption data or none

---

#### get-development-indicators
Retrieves development indicators.

**Parameters:**
- `city-id` (uint): City identifier
- `year` (uint): Year

**Returns:** Development indicators or none

---

#### get-data-provider
Retrieves data provider information.

**Parameters:**
- `provider` (principal): Provider's address

**Returns:** Provider data or none

---

#### get-total-cities
Returns total number of registered cities.

**Returns:** `(ok uint)`

---

#### get-total-infrastructure-spending
Returns cumulative infrastructure spending across all cities.

**Returns:** `(ok uint)`

---

#### get-data-providers-count
Returns total number of authorized data providers.

**Returns:** `(ok uint)`

---

#### is-authorized-provider
Checks if an address is an authorized active provider.

**Parameters:**
- `provider` (principal): Provider's address

**Returns:** `(ok bool)`

---

## Deployment Guide

### Testnet Deployment

1. Configure Clarinet for testnet in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure adequate STX balance for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on Stacks Explorer

### Post-Deployment Steps

1. Record the deployed contract address
2. Authorize initial data providers using `authorize-data-provider`
3. Register initial cities using `register-city`
4. Configure monitoring and analytics tools to query contract data

## Security Notes

### Access Control

- **Owner Privileges**: The contract owner (deployer) has exclusive rights to register cities, authorize/revoke data providers, and deactivate cities
- **Data Provider Authorization**: Only authorized data providers and the owner can update metrics and spending data
- **Immutability**: Once deployed, the contract logic cannot be changed; only data can be updated by authorized parties

### Best Practices

1. **Key Management**: Secure the private key of the contract owner account
2. **Provider Vetting**: Thoroughly vet organizations before authorizing them as data providers
3. **Data Validation**: All percentage-based metrics are validated to be within 0-100 range
4. **Audit Trail**: All updates include the updating principal and block height for transparency
5. **City Activation**: Inactive cities cannot receive metric updates, providing control over data quality

### Known Limitations

- City IDs must be unique and are assigned manually by the owner
- No built-in data aggregation or statistical functions (handled off-chain)
- Percentage metrics use integer values (0-100), not decimals
- Spending amounts are in microSTX or abstract units depending on implementation context
- Historical data updates are possible, requiring off-chain validation of temporal consistency

### Auditing

This contract has not undergone a formal security audit. Users should:
- Review the contract code before deployment
- Test thoroughly on testnet before mainnet deployment
- Consider engaging professional auditors for production use
- Monitor contract interactions and data updates regularly

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a detailed description

## License

Specify your license here (e.g., MIT, Apache 2.0, GPL)

## Contact

For questions, issues, or collaboration inquiries, please open an issue in the repository or contact the project maintainers.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Thanks to the Stacks and Clarinet development communities for their tools and documentation.
