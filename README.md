
A blockchain-based system for nonprofit organizations to report verified outcomes and receive milestone-based funding releases through transparent smart contract execution.

## Overview

This platform enables nonprofits to establish measurable impact goals tied to automated fund distribution. Organizations submit evidence of achievement, stakeholders verify the claims, and funds are released programmatically when milestones are met.

## Core Features

### Milestone-Based Funding
- Organizations register campaigns with specific deliverable targets
- Funders deposit resources into escrow for each registered campaign
- Funds unlock automatically when verified milestones are achieved

### Impact Verification System
- Multiple validators confirm reported outcomes before fund release
- Configurable threshold for consensus (default: majority approval)
- Transparent audit trail of all verification activities

### Performance Tracking
- Real-time dashboard of active campaigns and their progress
- Historical records of completed milestones and fund distributions
- Organization reputation scoring based on successful deliveries

### Fund Management
- Secure escrow holding contributor deposits
- Automatic distribution upon milestone verification
- Refund mechanisms for unmet objectives or cancelled initiatives

## Technical Architecture

The system consists of a single smart contract managing:
- Campaign registration and configuration
- Milestone definition and tracking
- Validator assignment and verification workflow
- Automated fund custody and release logic
- Performance metrics and reputation scoring

## Data Structures

### Campaigns
Each campaign contains:
- Unique identifier
- Managing organization
- Funding target and current balance
- Milestone definitions and completion status
- Active validator pool

### Milestones
Each milestone includes:
- Description and expected outcome
- Required evidence format
- Verification threshold
- Completion timestamp
- Fund allocation percentage

### Validators
Validator records track:
- Authorization status
- Verification history
- Reliability metrics

## Usage Workflow

1. **Campaign Creation**: Organization defines objectives and milestones
2. **Fund Contribution**: Supporters deposit tokens to campaign escrow
3. **Milestone Reporting**: Organization submits evidence of achievement
4. **Verification Process**: Validators review and approve/reject claims
5. **Automatic Distribution**: Contract releases funds when threshold is met
6. **Performance Recording**: System updates organization reputation scores

## Security Considerations

- Only authorized validators can verify milestones
- Organizations cannot withdraw funds without proper verification
- All state changes are immutable and publicly auditable
- Time-locked mechanisms prevent premature fund access

## Development

Built with Clarity smart contract language on Stacks blockchain.

### Prerequisites
- Clarinet CLI
- Node.js and npm

### Testing
```bash
clarinet check
clarinet test
```

## License

MIT

# NGO Donor Impact Dashboard

A blockchain-based transparency platform that enables NGO donors to track their contributions in real-time and visualize exactly how their funds are allocated and spent across various programs and initiatives.

## Overview

This smart contract system provides a transparent, immutable record of donations and expenditures for non-governmental organizations. Donors receive tokenized representations of their contributions and can monitor fund allocation, program spending, and measurable impact outcomes through on-chain data.

## Core Features

### Donor Management
- Registration of donors with unique identifiers
- Token issuance representing donated amounts
- Comprehensive donation history tracking
- Real-time balance queries

### Fund Allocation
- Multi-program fund distribution
- Category-based spending tracking (operations, programs, beneficiaries, admin)
- Transparent allocation percentages
- Timestamped allocation records

### Impact Reporting
- Quantifiable metrics for each program
- Beneficiary count tracking
- Outcome measurement and reporting
- Milestone achievement recording

### Spending Transparency
- Detailed expenditure logging
- Multi-category spending breakdown
- Verification status for completed expenses
- Linking expenses to specific programs

### NGO Administration
- Multi-administrator support
- Program creation and management
- Spending authorization controls
- Impact metric updates

## Key Functions

### Administrative
- `initialize-ngo`: Set up NGO with contract deployer as admin
- `add-administrator`: Grant admin rights to addresses
- `create-program`: Register new programs with funding goals
- `update-program-status`: Activate or deactivate programs

### Donation Management
- `register-donation`: Record new donations and issue tokens
- `get-donor-info`: Retrieve donor details and totals
- `get-donation-history`: View all donations by donor

### Fund Operations
- `allocate-funds`: Distribute funds to programs with category breakdown
- `record-expenditure`: Log actual spending with descriptions
- `verify-expenditure`: Mark expenses as verified
- `get-program-allocations`: View all allocations for a program

### Impact Tracking
- `record-impact-metric`: Document measurable outcomes
- `get-program-impact`: Retrieve impact data for programs
- `get-total-impact`: Aggregate impact across all programs

### Reporting
- `get-spending-breakdown`: Category-wise spending analysis
- `get-program-utilization`: Compare allocated vs spent funds
- `get-ngo-statistics`: Overall organizational metrics

## Data Structures

### Donor Record
- Total donated amount
- Token balance
- Registration timestamp
- Donation count

### Program
- Name and description
- Funding goal and raised amount
- Active status
- Administrator address

### Allocation
- Program identifier
- Allocated amount
- Category percentages (operations, programs, beneficiaries, admin)
- Timestamp and allocator

### Expenditure
- Linked program
- Amount and category
- Description and recipient
- Verification status
- Timestamp

### Impact Metric
- Program identifier
- Beneficiaries reached
- Outcome description
- Quantifiable metric value
- Reporting timestamp

## Security Features

- Administrator-only functions for critical operations
- Input validation on all parameters
- Balance checks before fund operations
- Immutable donation records
- Transparent audit trail

## Usage Workflow

1. **Setup**: Deploy contract and initialize NGO
2. **Program Creation**: Admins create programs with funding targets
3. **Donation Recording**: Register donations and issue tracking tokens
4. **Fund Allocation**: Distribute funds to active programs
5. **Spending Execution**: Record expenditures as they occur
6. **Impact Documentation**: Log measurable outcomes and metrics
7. **Transparency**: Donors query their dashboard data anytime

## Benefits

- **For Donors**: Complete visibility into fund usage and impact
- **For NGOs**: Streamlined reporting and enhanced credibility
- **For Beneficiaries**: Increased accountability and program effectiveness
- **For Regulators**: Auditable trail of all financial activities

## Technical Specifications

- Built with Clarity smart contract language
- Designed for Stacks blockchain
- Zero external dependencies
- Optimized for read-heavy operations
- Efficient data structure design

## Development

The project uses Clarinet for development and testing:

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Launch console
clarinet console
```

## License

MIT License
