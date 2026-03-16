
## Overview

NFT Memorials provides a digital preservation system where users can create memorial tokens containing biographical information, life events, personal messages, and tributes. Each memorial is stored permanently on-chain, ensuring that these important stories remain accessible for generations to come.

## Key Features

### Memorial Creation
- Mint unique memorial NFTs with customizable metadata
- Store personal stories, life events, and biographical details
- Set privacy controls (public or restricted access)
- Define memorial categories (tribute, biography, milestone, family history)

### Access Management
- Memorial owners control who can view private content
- Grant or revoke viewing permissions to specific addresses
- Public memorials are accessible to anyone
- Transfer ownership while maintaining memorial integrity

### Tribute System
- Community members can leave tributes on public memorials
- Tributes are permanently recorded with timestamp and author
- View complete tribute history for each memorial
- Optional tribute moderation by memorial owner

### Memorial Metadata
- Title and description fields for memorial context
- Creation timestamp automatically recorded
- Category classification for organization
- Media URI storage for linking external content (images, videos, documents)

### Statistics & Discovery
- Track total memorials created on the platform
- View individual memorial tribute counts
- Query memorials by owner or category
- Public memorial browsing and discovery

## Contract Architecture

The smart contract manages:
- **NFT Standard Compliance**: SIP-009 compliant non-fungible tokens
- **Memorial Storage**: On-chain data structures for memorial content
- **Access Control**: Permission management for private memorials
- **Tribute Management**: System for community contributions
- **Ownership Transfer**: Secure NFT transfer mechanisms

## Usage Scenarios

### Personal Memorials
Create lasting tributes to family members, preserving their stories, achievements, and impact on loved ones.

### Life Milestones
Document significant personal achievements, career highlights, or transformative life experiences.

### Family History
Build generational records that can be passed down, creating a permanent family archive.

### Community Tributes
Allow communities to collectively honor influential individuals through shared memorial spaces.

## Technical Details

**Blockchain**: Stacks  
**Language**: Clarity  
**Token Standard**: SIP-009 NFT  
**Storage**: On-chain data maps and variables

## Development

This project uses Clarinet for Clarity smart contract development.

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for testing)

### Commands

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Data Privacy

While blockchain data is inherently public, this contract provides privacy controls:
- Private memorials restrict content visibility
- Access permissions managed through explicit grants
- Public memorials optimize for discovery and community engagement
- Media content can be stored off-chain with on-chain references

## Security Considerations

- Only memorial owners can modify access permissions
- Memorial content is immutable once created
- Tribute submissions cannot be deleted (only new ones added)
- NFT transfers follow standard security patterns
- No administrative override capabilities

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome. Please ensure all changes pass `clarinet check` and include appropriate tests.
