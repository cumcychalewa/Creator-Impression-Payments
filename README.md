# Creator Impression Payments 📊💰

A Stacks blockchain smart contract that enables **pay-per-impression** micropayments to content creators using on-chain verification and automated distribution.

## ✨ Features

- 🎨 **Creator Registration**: Content creators can register on-chain
- 📈 **Impression Tracking**: Verified impression counting with blockchain timestamps
- 💵 **Automatic Payments**: Instant micropayments per verified impression
- 🔐 **Secure Verification**: On-chain impression validation and fraud prevention
- 📊 **Analytics**: Real-time creator stats and earnings tracking
- ⚙️ **Admin Controls**: Configurable impression rates and contract management

## 🚀 Quick Start

### Deploy Contract
```bash
clarinet deploy
```

### Register as Creator
```clarity
(contract-call? .Creator-Impression-Payments register-creator)
```

### Record Impression
```clarity
(contract-call? .Creator-Impression-Payments record-impression 'ST1CREATOR-ADDRESS)
```

## 📖 Usage Guide

### For Creators

1. **Register**: Call `register-creator` to join the platform
2. **Get Active**: Your account is automatically activated upon registration
3. **Earn**: Receive payments automatically when impressions are recorded
4. **Track**: Monitor your stats with `get-creator-stats`

### For Platform Operators

1. **Fund Contract**: Use `fund-contract` to add STX for impression payments
2. **Set Rates**: Configure impression payment rates with `set-impression-rate`
3. **Batch Process**: Record multiple impressions using `batch-record-impressions`
4. **Monitor**: Track total creators and contract balance

### For Advertisers/Publishers

1. **Record Views**: Call `record-impression` when content is viewed
2. **Bulk Recording**: Use batch functions for high-volume operations
3. **Verify**: All impressions are automatically verified on-chain

## 🔧 Contract Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|---------|
| `register-creator` | Register as content creator | Anyone |
| `record-impression` | Record verified impression | Anyone |
| `batch-record-impressions` | Record multiple impressions | Anyone |
| `deactivate-creator` | Pause impression payments | Creator |
| `reactivate-creator` | Resume impression payments | Creator |
| `fund-contract` | Add STX to payment pool | Anyone |
| `set-impression-rate` | Configure payment rate | Owner |
| `withdraw-funds` | Withdraw contract funds | Owner |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-creator` | Creator details | Creator data |
| `get-impression` | Impression details | Impression data |
| `get-creator-stats` | Complete creator analytics | Stats object |
| `get-impression-rate` | Current payment rate | Rate in µSTX |
| `get-contract-balance` | Available payment funds | Balance in µSTX |
| `calculate-earnings` | Estimate earnings | Projected µSTX |

## 💡 Key Concepts

### Impression Verification
- Each impression is timestamped with block height
- Automatic verification prevents duplicate payments
- On-chain tracking ensures transparency

### Payment Distribution
- Immediate payment upon impression recording
- Configurable rates (default: 10 µSTX per impression)
- Automatic transfer from contract to creator

### Creator Management
- Self-service registration and account control
- Active/inactive status management
- Comprehensive earnings tracking

## 🛠️ Configuration

### Default Settings
- **Impression Rate**: 10 µSTX per impression
- **Minimum Gap**: 10 blocks between impressions
- **Batch Limit**: 100 impressions per transaction

### Customization
```clarity
;; Set custom impression rate (owner only)
(contract-call? .Creator-Impression-Payments set-impression-rate u25)

;; Configure minimum impression gap
(contract-call? .Creator-Impression-Payments set-min-impression-gap u5)
```

## 📊 Analytics & Monitoring

### Creator Stats
```clarity
;; Get comprehensive creator analytics
(contract-call? .Creator-Impression-Payments get-creator-stats 'ST1CREATOR-ADDRESS)

;; Returns: {
;;   registered-at: u12345,
;;   total-impressions: u1000,
;;   total-earned: u10000,
;;   active: true,
;;   impression-count: u1000
;; }
```

### Contract Metrics
```clarity
;; Monitor contract health
(contract-call? .Creator-Impression-Payments get-total-creators)
(contract-call? .Creator-Impression-Payments get-contract-balance)
```

## 🔒 Security Features

- **Owner-only admin functions**: Critical operations restricted to contract deployer
- **Creator authentication**: Only registered creators can receive payments
- **Balance validation**: Prevents payments exceeding available funds
- **Input validation**: All parameters validated before execution

## 🏗️ Architecture

The contract uses three main data structures:
- **Creators Map**: Stores creator registration and stats
- **Impressions Map**: Records individual impression data
- **Counters Map**: Tracks impression counts per creator

## 📝 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation requires contract owner |
| u101 | `err-not-creator` | Creator not found or inactive |
| u102 | `err-invalid-impression` | Invalid impression data |
| u103 | `err-insufficient-funds` | Contract lacks payment funds |
| u104 | `err-creator-exists` | Creator already registered |
| u105 | `err-creator-not-found` | Creator not in system |
| u106 | `err-invalid-amount` | Invalid amount parameter |

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push branch: `git push origin feature/amazing-feature`
5. Open Pull Request

## 📄 License

MIT License - see LICENSE file for details

---

**Built with ❤️ for the creator economy on Stacks blockchain** 🔗
