# PixelProof: Authenticated Image NFT Protocol

A SIP-009 compliant NFT smart contract for verifiable image ownership and provenance tracking on the Stacks blockchain. PixelProof enables creators to mint authenticated digital images with cryptographic proof of origin, ensuring transparent and immutable ownership records.

## Overview

PixelProof provides a robust infrastructure for digital artists, photographers, and content creators to tokenize their work with comprehensive provenance data. Each NFT includes IPFS content storage, cryptographic image hashing, and detailed metadata tracking from the moment of creation.

## Features

### Core NFT Functionality
- SIP-009 standard compliance for interoperability
- Mint authenticated image NFTs with comprehensive metadata
- Transfer tokens between principals
- Single token approval mechanism
- Operator approval for all tokens
- Token ownership verification
- Unique token URI generation

### Provenance Tracking
- IPFS content hash storage (up to 64 characters)
- Cryptographic image hash for verification (up to 128 characters)
- Artwork title (up to 128 UTF-8 characters)
- Artwork description (up to 512 UTF-8 characters)
- Original creator principal recording
- Creation block height timestamp

### Administrative Controls
- Toggle minting status (enable/disable)
- Update base metadata URI
- Contract deployer-only access for admin functions

## Contract Functions

### Read-Only Functions

#### `get-last-token-id`
Returns the current total supply of minted tokens.

**Returns:** `(response uint uint)`

#### `get-token-uri (token-id uint)`
Retrieves the metadata URI for a specific token.

**Parameters:**
- `token-id`: The unique identifier of the token

**Returns:** `(response (optional (string-ascii 256)) uint)`

#### `get-owner (token-id uint)`
Returns the current owner of a token.

**Parameters:**
- `token-id`: The unique identifier of the token

**Returns:** `(response (optional principal) uint)`

#### `get-approved (token-id uint)`
Gets the approved principal for a specific token.

**Parameters:**
- `token-id`: The unique identifier of the token

**Returns:** `(response (optional principal) uint)`

#### `is-approved-for-all (owner principal) (operator principal)`
Checks if an operator is approved to manage all tokens for an owner.

**Parameters:**
- `owner`: The token owner's principal
- `operator`: The operator's principal

**Returns:** `bool`

#### `get-image-provenance (token-id uint)`
Retrieves complete provenance data for a token.

**Parameters:**
- `token-id`: The unique identifier of the token

**Returns:** `(optional {ipfs-content-hash, artwork-title, artwork-description, cryptographic-image-hash, original-creator, creation-block-height})`

#### `does-token-exist (token-id uint)`
Verifies if a token has been minted.

**Parameters:**
- `token-id`: The unique identifier of the token

**Returns:** `bool`

#### `get-contract-info`
Returns comprehensive contract information including name, version, total supply, and minting status.

**Returns:** `{name, version, description, total-supply, minting-enabled, contract-uri}`

### Public Functions

#### `mint-authenticated-image`
Mints a new authenticated image NFT with complete provenance data.

**Parameters:**
- `recipient`: Principal to receive the newly minted token
- `ipfs-content-hash`: IPFS hash of the image content (1-64 characters)
- `artwork-title`: Title of the artwork (1-128 UTF-8 characters)
- `artwork-description`: Description of the artwork (0-512 UTF-8 characters)
- `cryptographic-image-hash`: Cryptographic hash of the image file (1-128 characters)

**Returns:** `(response uint uint)` - The newly minted token ID

**Events:** Emits a mint event with token-id, recipient, creator, ipfs-hash, and image-hash

#### `transfer (token-id uint) (sender principal) (recipient principal)`
Transfers a token from sender to recipient.

**Parameters:**
- `token-id`: The token to transfer
- `sender`: Current owner (must be tx-sender)
- `recipient`: New owner

**Returns:** `(response bool uint)`

**Events:** Emits a transfer event with token-id, sender, recipient, and block-height

#### `set-approved (token-id uint) (approved principal)`
Approves a principal to manage a specific token.

**Parameters:**
- `token-id`: The token to approve
- `approved`: Principal to grant approval to

**Returns:** `(response bool uint)`

#### `set-approval-for-all (operator principal) (approved bool)`
Sets operator approval for all tokens owned by the caller.

**Parameters:**
- `operator`: Principal to set as operator
- `approved`: Whether to grant or revoke approval

**Returns:** `(response bool uint)`

#### `toggle-minting-status (enabled bool)`
Enables or disables minting functionality. Admin only.

**Parameters:**
- `enabled`: Boolean flag for minting status

**Returns:** `(response bool uint)`

**Access:** Contract deployer only

#### `update-base-uri (new-uri (string-ascii 256))`
Updates the base metadata URI for the contract. Admin only.

**Parameters:**
- `new-uri`: New base URI (1-256 characters)

**Returns:** `(response bool uint)`

**Access:** Contract deployer only

## Error Codes

- `u100` - ERR-OWNER-ONLY: Function restricted to contract owner
- `u101` - ERR-NOT-TOKEN-OWNER: Caller is not the token owner
- `u102` - ERR-TOKEN-NOT-FOUND: Token does not exist
- `u104` - ERR-TOKEN-ALREADY-EXISTS: Token ID already minted
- `u105` - ERR-UNAUTHORIZED-ACCESS: Action not authorized
- `u106` - ERR-INVALID-METADATA: Metadata validation failed
- `u107` - ERR-INVALID-RECIPIENT: Invalid recipient principal
- `u108` - ERR-INVALID-PRINCIPAL: Invalid principal address
- `u109` - ERR-SELF-APPROVAL: Cannot approve self

## Data Structures

### NFT Ownership
Maps token IDs to owner principals.

### Single Token Approval
Maps token IDs to approved principals for transfers.

### All Tokens Approval
Maps owner-operator pairs to approval status.

### Image Provenance Data
Stores comprehensive metadata for each token:
- IPFS content hash
- Artwork title
- Artwork description
- Cryptographic image hash
- Original creator principal
- Creation block height