# TrustMatrix - Decentralized Trust Scoring System

TrustMatrix is a comprehensive smart contract built on the Stacks blockchain that enables decentralized trust scoring and credibility tracking across multiple ecosystems and platforms.

## 🎯 Overview

TrustMatrix creates a transparent, immutable trust network where participants can assess each other's credibility through a collateral-backed system. The platform aggregates trust assessments to generate reliable trust scores that can be utilized across various decentralized applications and ecosystems.

## ✨ Key Features

- **Decentralized Trust Scoring**: Peer-to-peer trust assessments with collateral requirements
- **Cross-Ecosystem Integration**: Support for multiple platforms and applications
- **Collateral-Backed Assessments**: Minimum 1 STX collateral requirement to prevent spam
- **Validation System**: Admin-controlled participant validation for enhanced credibility
- **Transparent Scoring**: Open algorithm for trust score calculations
- **Anti-Gaming Mechanisms**: Prevention of self-assessments and duplicate ratings

## 🏗️ Architecture

### Core Components

1. **Participant Profiles**: Store trust scores, assessment counts, and validation status
2. **Trust Assessments**: Record peer evaluations with collateral backing
3. **Ecosystem Integrations**: Manage external platform connections and weights

### Data Structures

- **participant-profiles**: Core user data including trust scores and collateral
- **trust-assessments**: Individual assessment records between participants
- **ecosystem-integrations**: Platform integration configurations

## 🚀 Getting Started

### Deployment 

Deploy the contract to Stacks using Clarinet or your preferred deployment tool:

```bash
clarinet deploy --network testnet
```

## 📊 Trust Scoring Algorithm

Trust scores range from 0 to 10,000 (0-100% when displayed):

- **Initial Score**: 5,000 (50% - neutral starting point)
- **Assessment Range**: 1-10 scale for individual assessments
- **Calculation**: Weighted average of all received assessments
- **Scaling**: Individual scores are scaled by 1,000 for precision

## 🔐 Security Features

- **Collateral Requirements**: 1 STX minimum stake per assessment
- **Self-Assessment Prevention**: Users cannot rate themselves
- **Duplicate Protection**: One assessment per assessor-participant pair
- **Admin Controls**: Validation and ecosystem management restricted to admins

## 🌐 Ecosystem Integration

TrustMatrix supports integration with external platforms through:

- **Ecosystem Registration**: Admin-controlled platform onboarding
- **Weight Management**: Configurable trust score weights per ecosystem
- **External Admin Support**: Delegated management capabilities

## 📖 API Reference

### Public Functions

- `enroll-participant()`: Register a new participant
- `submit-trust-assessment(participant, score, type)`: Submit trust evaluation
- `validate-participant-profile(participant)`: Admin validation (admin only)
- `register-ecosystem(name, admin, weight)`: Add ecosystem integration (admin only)

### Read-Only Functions

- `get-participant-profile(participant)`: Retrieve participant data
- `get-trust-assessment(assessor, participant)`: Get specific assessment
- `get-total-participants()`: Total enrolled participants
- `is-participant-validated(participant)`: Check validation status
- `get-trust-percentage(participant)`: Trust score as percentage
- `get-ecosystem-info(ecosystem)`: Ecosystem integration details

## 🛡️ Error Codes

- `u400`: Access denied
- `u401`: Invalid score (must be 1-10)
- `u402`: Self-assessment not allowed
- `u403`: Participant not found
- `u404`: Duplicate assessment
- `u405`: Insufficient collateral

## 🤝 Contributing

We welcome contributions to TrustMatrix! Please:

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Submit a pull request
