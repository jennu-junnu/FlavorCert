# FlavorCert

A blockchain-based spice batch certification system built on the Stacks blockchain using Clarity smart contracts. FlavorCert provides on-chain authentication and origin proof for spice batches, helping combat counterfeiting and ensuring supply chain transparency.

## Overview

FlavorCert enables certified spice producers to issue tamper-proof digital certificates for their spice batches. Each batch receives a unique non-fungible token (NFT) that serves as an immutable record of origin, quality, and authenticity. This system provides consumers, distributors, and retailers with a trustless verification mechanism to combat counterfeit spices in the global supply chain.

## Features

- **Producer Certification Management**: Contract owner can register and manage certified spice producers
- **Batch Certificate Issuance**: Certified producers can issue digital certificates for spice batches
- **NFT-Based Authentication**: Each batch receives a unique NFT for tamper-proof identification
- **Origin Tracking**: Records detailed origin information including country, region, and harvest date
- **Quality Documentation**: Stores quality grades and certification dates on-chain
- **Transfer Mechanism**: Batch certificates can be transferred to new owners (distributors, retailers)
- **Verification Tracking**: Tracks how many times a batch has been verified and when
- **Producer Status Control**: Ability to revoke and reactivate producer certifications
- **Metadata Support**: Optional URI field for additional off-chain metadata

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: Non-fungible token (NFT) implementation
- **Contract Name**: FlavorCert
- **Version**: 1.0.0

### Data Structures

#### Certified Producers
```clarity
{
    name: string-ascii (max 100 chars),
    location: string-ascii (max 100 chars),
    certified-at: uint (block height),
    active: bool
}
```

#### Spice Batches
```clarity
{
    producer: principal,
    spice-type: string-ascii (max 50 chars),
    origin-country: string-ascii (max 50 chars),
    origin-region: string-ascii (max 100 chars),
    harvest-date: uint,
    certification-date: uint (block height),
    weight-kg: uint,
    quality-grade: string-ascii (max 20 chars),
    certifier: principal,
    metadata-uri: optional string-ascii (max 256 chars)
}
```

#### Batch Verifications
```clarity
{
    verification-count: uint,
    last-verified: uint (block height)
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- A Stacks wallet for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FlavorCert
```

2. Navigate to the contract directory:
```bash
cd FlavorCert_contract
```

3. Install dependencies (if any):
```bash
npm install
```

4. Verify the installation:
```bash
clarinet --version
```

## Usage Examples

### Adding a Certified Producer

Only the contract owner can add certified producers:

```clarity
(contract-call? .FlavorCert add-certified-producer
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Saffron Farms Ltd"
    "Kashmir, India")
```

### Issuing a Batch Certificate

Certified producers can issue batch certificates:

```clarity
(contract-call? .FlavorCert issue-batch-certificate
    "Saffron"                    ;; spice-type
    "India"                      ;; origin-country
    "Kashmir Valley"             ;; origin-region
    u1700000000                  ;; harvest-date (timestamp)
    u50                          ;; weight-kg
    "Grade A"                    ;; quality-grade
    (some "ipfs://QmHash..."))   ;; metadata-uri (optional)
```

### Verifying a Batch

Anyone can verify a batch and increment its verification counter:

```clarity
(contract-call? .FlavorCert verify-batch u1)
```

### Transferring a Batch Certificate

The current owner can transfer the batch certificate:

```clarity
(contract-call? .FlavorCert transfer-batch
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Retrieving Batch Information

Read-only function to get batch details:

```clarity
(contract-call? .FlavorCert get-batch-info u1)
```

### Checking Producer Certification Status

```clarity
(contract-call? .FlavorCert is-producer-certified
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### add-certified-producer
```clarity
(add-certified-producer (producer principal) (name (string-ascii 100)) (location (string-ascii 100)))
```
Adds a new certified producer to the system. Only callable by contract owner.

**Parameters:**
- `producer`: Principal address of the producer
- `name`: Producer's business name
- `location`: Producer's geographic location

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not authorized (not contract owner)
- `u102`: Producer already exists

---

#### revoke-producer
```clarity
(revoke-producer (producer principal))
```
Revokes a producer's certification without removing their record. Only callable by contract owner.

**Parameters:**
- `producer`: Principal address of the producer to revoke

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not authorized (not contract owner)
- `u101`: Producer not found

---

#### reactivate-producer
```clarity
(reactivate-producer (producer principal))
```
Reactivates a previously revoked producer. Only callable by contract owner.

**Parameters:**
- `producer`: Principal address of the producer to reactivate

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not authorized (not contract owner)
- `u101`: Producer not found

---

#### issue-batch-certificate
```clarity
(issue-batch-certificate
    (spice-type (string-ascii 50))
    (origin-country (string-ascii 50))
    (origin-region (string-ascii 100))
    (harvest-date uint)
    (weight-kg uint)
    (quality-grade (string-ascii 20))
    (metadata-uri (optional (string-ascii 256))))
```
Issues a new batch certificate. Only callable by active certified producers.

**Parameters:**
- `spice-type`: Type of spice (e.g., "Saffron", "Turmeric")
- `origin-country`: Country of origin
- `origin-region`: Specific region within the country
- `harvest-date`: Unix timestamp or block height of harvest
- `weight-kg`: Batch weight in kilograms
- `quality-grade`: Quality classification
- `metadata-uri`: Optional IPFS or HTTP URI for additional data

**Returns:** `(response uint uint)` - Returns the new batch ID on success

**Errors:**
- `u105`: Producer not certified
- `u103`: Producer not active

---

#### transfer-batch
```clarity
(transfer-batch (batch-id uint) (recipient principal))
```
Transfers ownership of a batch certificate NFT.

**Parameters:**
- `batch-id`: ID of the batch to transfer
- `recipient`: Principal address of the new owner

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Batch not found
- `u103`: Not authorized (not current owner)

---

#### verify-batch
```clarity
(verify-batch (batch-id uint))
```
Verifies a batch's authenticity and increments its verification counter.

**Parameters:**
- `batch-id`: ID of the batch to verify

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Batch not found

---

### Read-Only Functions

#### get-producer-info
```clarity
(get-producer-info (producer principal))
```
Retrieves information about a certified producer.

**Returns:** `(optional producer-data)`

---

#### get-batch-info
```clarity
(get-batch-info (batch-id uint))
```
Retrieves complete information about a spice batch.

**Returns:** `(optional batch-data)`

---

#### get-batch-verifications
```clarity
(get-batch-verifications (batch-id uint))
```
Retrieves verification statistics for a batch.

**Returns:** `(optional verification-data)`

---

#### get-batch-owner
```clarity
(get-batch-owner (batch-id uint))
```
Returns the current owner of a batch certificate NFT.

**Returns:** `(response (optional principal) uint)`

---

#### is-producer-certified
```clarity
(is-producer-certified (producer principal))
```
Checks if a producer is certified and active.

**Returns:** `(response bool uint)`

---

#### get-current-batch-id
```clarity
(get-current-batch-id)
```
Returns the current batch ID nonce (total batches issued).

**Returns:** `(response uint uint)`

---

#### get-contract-owner
```clarity
(get-contract-owner)
```
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Only contract owner can perform this action |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-not-authorized | Caller not authorized for this action |
| u104 | err-invalid-batch | Invalid batch data provided |
| u105 | err-producer-not-certified | Producer is not certified |

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
cd FlavorCert_contract
clarinet console
```

2. The contract will be automatically deployed to the local devnet.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Alternatively, use the Stacks CLI or web-based deployment tools.

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production configuration

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. **Important**: Securely store the contract owner's private key. The contract owner has critical administrative privileges.

### Post-Deployment Steps

1. Verify contract deployment on a Stacks explorer
2. Add initial certified producers using `add-certified-producer`
3. Test batch issuance with a certified producer account
4. Document the deployed contract address for frontend integration

## Security Notes

### Access Control

- **Contract Owner Privileges**: The contract owner (set at deployment) has exclusive rights to:
  - Add certified producers
  - Revoke producer certifications
  - Reactivate revoked producers

- **Producer Privileges**: Only active certified producers can:
  - Issue batch certificates
  - Receive batch NFTs upon issuance

- **Owner Transfer Restrictions**: The contract owner cannot be changed after deployment. Plan accordingly.

### Best Practices

1. **Secure Key Management**:
   - Store the contract owner's private key in a hardware wallet or secure key management system
   - Use multi-signature wallets for production deployments if possible

2. **Producer Vetting**:
   - Thoroughly verify producer credentials before certification
   - Implement off-chain KYC processes for producer onboarding
   - Regularly audit certified producers for compliance

3. **Metadata Security**:
   - If using IPFS for metadata storage, ensure content is properly pinned
   - Validate metadata URIs before including in certificates
   - Consider using content-addressed storage for immutability

4. **Input Validation**:
   - The contract validates authorization but not data formats
   - Implement frontend validation for dates, weights, and text inputs
   - Ensure quality grades follow a standardized format

5. **Batch Transfers**:
   - Only the current NFT owner can transfer batch certificates
   - Transfers are irreversible, so implement confirmation mechanisms in UIs
   - Track ownership changes off-chain for audit trails

6. **Verification Tracking**:
   - Anyone can call `verify-batch`, so verification counts reflect interest, not formal audits
   - Implement separate off-chain processes for formal quality verification
   - Use verification counts as a transparency metric, not a quality guarantee

### Known Limitations

- **No Batch Updates**: Once issued, batch information cannot be modified. Ensure accuracy before issuance.
- **No Bulk Operations**: Each batch must be issued individually.
- **Producer Removal**: Producers can be deactivated but not removed from the map.
- **No Batch Burning**: Issued batch NFTs cannot be destroyed.
- **Block Height Timestamps**: Uses Stacks block height for timing, not Unix timestamps.

### Audit Recommendations

Before production use, consider:
- Third-party smart contract security audit
- Formal verification of critical functions
- Penetration testing of integrated frontend applications
- Legal review of certification claims and liability

## Testing

Run the test suite using Clarinet:

```bash
cd FlavorCert_contract
clarinet test
```

### Manual Testing Workflow

1. Deploy contract to devnet console
2. Add a test producer
3. Issue a batch certificate from the producer account
4. Verify the batch
5. Transfer the batch to another principal
6. Revoke and reactivate a producer
7. Attempt unauthorized actions to verify error handling

## Integration

### Frontend Integration

Use Stacks.js libraries to interact with the contract:

```javascript
import { openContractCall } from '@stacks/connect';
import { PostConditionMode, uintCV, stringAsciiCV, someCV } from '@stacks/transactions';

// Issue a batch certificate
const issueBatch = async () => {
  await openContractCall({
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'FlavorCert',
    functionName: 'issue-batch-certificate',
    functionArgs: [
      stringAsciiCV('Saffron'),
      stringAsciiCV('India'),
      stringAsciiCV('Kashmir Valley'),
      uintCV(1700000000),
      uintCV(50),
      stringAsciiCV('Grade A'),
      someCV(stringAsciiCV('ipfs://QmHash...'))
    ],
    postConditionMode: PostConditionMode.Allow,
    onFinish: (data) => {
      console.log('Batch issued:', data);
    }
  });
};
```

### API Integration

Query batch data using the Stacks API:

```bash
curl -X POST https://api.mainnet.hiro.so/v2/contracts/call-read/ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM/FlavorCert/get-batch-info \
  -H 'Content-Type: application/json' \
  -d '{
    "sender": "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM",
    "arguments": ["0x0100000000000000000000000000000001"]
  }'
```

## Use Cases

1. **Supply Chain Transparency**: Distributors and retailers can verify spice origin and authenticity
2. **Consumer Trust**: End consumers can scan QR codes to verify product certificates
3. **Regulatory Compliance**: Exporters can provide immutable proof of origin and quality
4. **Anti-Counterfeiting**: Each batch has a unique on-chain identifier that cannot be duplicated
5. **Insurance Claims**: Verifiable records for quality-based insurance claims
6. **Trade Finance**: Banks can verify shipment authenticity for trade financing

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

This project is provided as-is for educational and commercial use. Please add an appropriate license file based on your requirements.

## Support

For issues, questions, or contributions, please open an issue on the project repository.

## Acknowledgments

Built on the Stacks blockchain using the Clarity smart contract language. Designed to promote transparency and authenticity in the global spice trade.
