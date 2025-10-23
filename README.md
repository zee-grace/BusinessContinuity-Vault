# Business Continuity Vault

A secure smart contract built on the Stacks blockchain for managing business continuity by enabling the transfer of business credentials, access keys, and operational documents to designated partners or family members.

## Overview

The Business Continuity Vault provides a decentralized solution for business owners to securely store and transfer critical business information to trusted beneficiaries. This ensures business continuity in case of emergencies, succession planning, or planned transfers.

## Features

- 🔐 **Secure Storage** - Store encrypted business credentials on-chain
- 👥 **Beneficiary Management** - Designate trusted partners or family members
- 🔄 **Update Control** - Modify credentials before transfer
- ✅ **Transfer Activation** - Control when beneficiaries gain access
- 🛡️ **Access Control** - Strict permissions and authorization checks
- 📊 **Multi-Vault Support** - Create up to 50 vaults per user

## Smart Contract Functions

### Public Functions

#### `create-vault`
Create a new vault with encrypted business data.

**Parameters:**
- `title` (string-ascii 100) - Vault title/description
- `encrypted-data` (string-ascii 500) - Encrypted credentials/documents
- `beneficiary` (principal) - Address of the designated beneficiary

**Returns:** `(ok vault-id)` - The ID of the newly created vault

**Example:**
```clarity
(contract-call? .business-continuity-vault create-vault 
    "Company Admin Credentials" 
    "encrypted-hash-ipfs-link" 
    'ST1BENEFICIARY...)
```

#### `update-vault-data`
Update the encrypted data in an existing vault (owner only).

**Parameters:**
- `vault-id` (uint) - ID of the vault to update
- `new-encrypted-data` (string-ascii 500) - New encrypted data

**Returns:** `(ok true)`

#### `update-beneficiary`
Change the designated beneficiary of a vault.

**Parameters:**
- `vault-id` (uint) - ID of the vault
- `new-beneficiary` (principal) - New beneficiary address

**Returns:** `(ok true)`

#### `activate-transfer`
Mark the vault as transferred, allowing beneficiary full access.

**Parameters:**
- `vault-id` (uint) - ID of the vault to transfer

**Returns:** `(ok true)`

#### `deactivate-vault`
Temporarily deactivate a vault (prevents access).

**Parameters:**
- `vault-id` (uint) - ID of the vault to deactivate

**Returns:** `(ok true)`

#### `reactivate-vault`
Reactivate a previously deactivated vault.

**Parameters:**
- `vault-id` (uint) - ID of the vault to reactivate

**Returns:** `(ok true)`

### Read-Only Functions

#### `get-vault`
Retrieve vault information by ID.

**Parameters:**
- `vault-id` (uint) - ID of the vault

**Returns:** Vault data or none

#### `get-user-vaults`
Get all vault IDs associated with a user.

**Parameters:**
- `user` (principal) - User address

**Returns:** List of vault IDs

#### `get-vault-count`
Get the total number of vaults created.

**Returns:** `(ok count)`

#### `can-access-vault`
Check if a user has access to a specific vault.

**Parameters:**
- `vault-id` (uint) - ID of the vault
- `user` (principal) - User address to check

**Returns:** `(ok true/false)`

## Data Structure

### Vault Object
```clarity
{
    owner: principal,              // Vault creator/owner
    title: string-ascii 100,       // Vault title
    encrypted-data: string-ascii 500,  // Encrypted credentials
    beneficiary: principal,        // Designated beneficiary
    is-active: bool,              // Vault active status
    created-at: uint,             // Block height of creation
    transferred: bool             // Transfer status
}
```

## Error Codes

- `u100` - Owner only operation
- `u101` - Vault not found
- `u102` - Unauthorized access
- `u103` - Already exists
- `u104` - Vault inactive

## Usage Workflow

### 1. Create a Vault
```clarity
;; Business owner creates a vault
(contract-call? .vault create-vault 
    "AWS Access Keys" 
    "ipfs://Qm...encrypted" 
    'ST1PARTNER...)
```

### 2. Update Credentials (Optional)
```clarity
;; Update encrypted data as needed
(contract-call? .vault update-vault-data 
    u1 
    "ipfs://Qm...updated-encrypted")
```

### 3. Activate Transfer
```clarity
;; When ready, activate transfer to beneficiary
(contract-call? .vault activate-transfer u1)
```

### 4. Beneficiary Access
```clarity
;; Beneficiary retrieves vault data
(contract-call? .vault get-vault u1)
```

## Security Best Practices

### Encryption
- **Never store plain text credentials on-chain**
- Use strong encryption (AES-256 or better) before storing data
- Store encryption keys securely off-chain
- Consider using multi-party encryption for added security

### Recommended Encryption Flow
1. Encrypt credentials with beneficiary's public key
2. Store encrypted data on IPFS or secure storage
3. Store IPFS hash or reference in the smart contract
4. Beneficiary decrypts with their private key upon transfer

### Access Management
- Regularly review and update beneficiary designations
- Use hardware wallets for contract interactions
- Test vault access before critical situations
- Keep backup copies of encryption keys in secure locations

## Deployment

### Prerequisites
- Clarinet CLI installed
- Stacks wallet with STX for deployment

### Steps
1. Clone the repository
2. Navigate to the contract directory
3. Test the contract:
   ```bash
   clarinet check
   clarinet test
   ```
4. Deploy to testnet:
   ```bash
   clarinet deploy --testnet
   ```
5. Deploy to mainnet:
   ```bash
   clarinet deploy --mainnet
   ```

## Testing

Run the test suite:
```bash
npm install
npm test
```

## Use Cases

- **Business Succession Planning** - Transfer admin credentials to successors
- **Emergency Access** - Family members access business accounts in emergencies
- **Partnership Transitions** - Smooth handover of operational access
- **Estate Planning** - Ensure business continuity after owner's passing
- **Multi-signature Alternatives** - Controlled credential sharing

## Limitations

- Maximum 500 characters for encrypted data (store IPFS links for larger data)
- Maximum 50 vaults per user
- Vault IDs are sequential and public
- Transfer is one-way (cannot be reversed once activated)

## Future Enhancements

- Multi-beneficiary support
- Time-locked transfers
- Dead man's switch functionality
- Integration with oracle services for automated triggers
- Support for NFT-based credential storage

## License

MIT License

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact: [Your Contact Information]
- Documentation: [Your Docs Link]

## Disclaimer

This smart contract is provided as-is. Users are responsible for:
- Proper encryption of sensitive data
- Secure key management
- Testing before production use
- Compliance with local regulations

