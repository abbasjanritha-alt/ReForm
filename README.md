
ReForm is a blockchain-based reward system designed to incentivize and track prisoner rehabilitation progress through tokenized achievements. This system promotes positive behavior change, skill development, and successful reintegration into society.

## 🎯 Project Overview

ReForm leverages blockchain technology to create a transparent, tamper-proof system for tracking rehabilitation milestones and distributing rewards to participating inmates. The system encourages participation in educational programs, vocational training, therapy sessions, and community service activities.

## 🏗️ System Architecture

### Core Components

1. **Rehabilitation Tokens Contract** (`rehabilitation-tokens.clar`)
   - Token minting and management
   - Progress tracking and milestone recording
   - Reward distribution system
   - Participant balance management

2. **Program Registry Contract** (`program-registry.clar`)
   - Rehabilitation program management
   - Participant enrollment and tracking
   - Program completion verification
   - Achievement certification system

## ✨ Key Features

### Token System
- **Redemption Points**: Earned through program participation
- **Milestone Rewards**: Bonus tokens for significant achievements
- **Progress Tracking**: Immutable record of rehabilitation journey
- **Incentive Structure**: Token-based reward system encouraging positive behavior

### Program Management
- **Program Registration**: Authorized personnel can create new programs
- **Participant Enrollment**: Secure enrollment system for inmates
- **Progress Monitoring**: Real-time tracking of program completion
- **Achievement Certification**: Blockchain-verified completion certificates

### Transparency & Accountability
- **Immutable Records**: All transactions and achievements permanently recorded
- **Audit Trail**: Complete history of token earnings and redemptions
- **Administrative Controls**: Role-based access for prison staff and administrators
- **Fraud Prevention**: Blockchain security prevents manipulation of records

## 🎮 How It Works

### For Inmates
1. **Enrollment**: Get registered in available rehabilitation programs
2. **Participation**: Attend classes, complete assignments, show good behavior
3. **Earn Tokens**: Receive tokens for program milestones and achievements
4. **Track Progress**: View personal rehabilitation journey and token balance
5. **Redeem Rewards**: Use tokens for privileges, commissary items, or future benefits

### For Administrators
1. **Program Setup**: Create and configure rehabilitation programs
2. **Monitor Progress**: Track participant engagement and completion rates
3. **Issue Rewards**: Distribute tokens for verified achievements
4. **Generate Reports**: Access comprehensive analytics and progress reports
5. **Manage System**: Oversee token economics and program effectiveness

## 🔧 Smart Contract Functions

### Rehabilitation Tokens Contract

#### Core Functions
- `mint-tokens(recipient, amount, reason)` - Issue tokens for achievements
- `get-balance(user)` - Check user's token balance
- `transfer-tokens(sender, recipient, amount)` - Transfer tokens between accounts
- `redeem-tokens(user, amount, purpose)` - Redeem tokens for rewards

#### Administrative Functions
- `set-admin(new-admin)` - Update contract administrator
- `pause-contract()` - Emergency pause functionality
- `update-token-rate(program-type, new-rate)` - Adjust token reward rates

### Program Registry Contract

#### Program Management
- `register-program(name, description, token-reward)` - Create new programs
- `enroll-participant(user, program-id)` - Enroll user in program
- `complete-milestone(user, program-id, milestone)` - Record milestone completion
- `graduate-participant(user, program-id)` - Mark program completion

#### Query Functions
- `get-program-info(program-id)` - Get program details
- `get-participant-status(user, program-id)` - Check enrollment status
- `get-completion-rate(program-id)` - Calculate program success rate

## 📊 Token Economics

### Earning Opportunities
- **Basic Participation**: 10 tokens per program session
- **Milestone Achievement**: 50-100 tokens per major milestone
- **Program Completion**: 500 tokens for full program graduation
- **Good Behavior**: 25 tokens per month of positive conduct
- **Community Service**: 30 tokens per hour of service

### Redemption Options
- **Commissary Credits**: 100 tokens = $10 commissary credit
- **Extra Privileges**: Phone calls, recreation time, library access
- **Educational Materials**: Books, supplies, certification fees
- **Job Training**: Advanced vocational program access
- **Release Preparation**: Job placement assistance, transitional housing aid

## 🛡️ Security Features

- **Role-Based Access**: Different permission levels for inmates, guards, and administrators
- **Audit Logging**: All token transactions permanently recorded
- **Anti-Fraud Measures**: Prevention of token manipulation or double-spending
- **Data Privacy**: Personal information protected while maintaining transparency
- **Emergency Controls**: Admin functions for system maintenance and security

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm/yarn
- Basic understanding of Clarity smart contracts

### Installation
```bash
# Clone the repository
git clone <repository-url>
cd ReForm

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

### Deployment
```bash
# Deploy to testnet
clarinet publish --testnet

# Deploy to mainnet
clarinet publish --mainnet
```

## 📈 Impact & Benefits

### For Inmates
- **Motivation**: Clear incentives for positive behavior and skill development
- **Progress Visibility**: Transparent tracking of rehabilitation journey
- **Preparation**: Better preparation for successful reintegration
- **Recognition**: Formal acknowledgment of rehabilitation efforts

### For Correctional Facilities
- **Reduced Recidivism**: Evidence-based approach to rehabilitation
- **Improved Behavior**: Token incentives promote positive conduct
- **Data Analytics**: Comprehensive insights into program effectiveness
- **Resource Optimization**: Better allocation of rehabilitation resources

### For Society
- **Public Safety**: More effective rehabilitation reduces repeat offenses
- **Cost Savings**: Reduced incarceration costs through better outcomes
- **Social Benefits**: Successful reintegration benefits entire community
- **Innovation**: Pioneering use of blockchain for social good

## 🔮 Future Enhancements

- **Mobile App**: User-friendly interface for participants and staff
- **NFT Certificates**: Unique digital certificates for major achievements
- **Cross-Facility**: Network effects across multiple correctional facilities
- **Post-Release**: Continued support and tracking after release
- **Integration**: Connection with job placement and housing services

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

We welcome contributions to improve the ReForm system. Please read our contributing guidelines and submit pull requests for any enhancements.

## 📞 Support

For questions, issues, or collaboration opportunities, please contact the ReForm development team.

---

**ReForm**: Transforming rehabilitation through blockchain innovation. Building better futures, one token at a time.