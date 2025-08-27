# Storage Layout - SimpleERC1155
# DO NOT CHANGE THIS ORDER!

## Constants (NOT in storage - no slots)
- Gold_ID = 0 (constant)
- Silver_ID = 1 (constant) 
- Bronze_ID = 2 (constant)

## Storage Variables:

### Slot 0: _baseUri (string)
- Type: string
- Purpose: Base URI for token metadata

### Slot 1: signerCount (uint256) 
- Type: uint256
- Purpose: Tracks number of authorized signers

### Slot 2: redeemedVouchers (mapping)
- Type: mapping(bytes32 => bool)
- Purpose: Prevents voucher double-spending

### Slot 3: authorizedSigners (mapping)
- Type: mapping(address => bool)
- Purpose: Tracks authorized voucher signers

### Slots 4-53: __gap (RESERVED)
- 50 slots reserved for future upgrades
- NEVER use these for new variables yet