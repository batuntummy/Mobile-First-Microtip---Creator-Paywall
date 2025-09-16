# 📱 Mobile-First Microtip & Creator Paywall

A decentralized content monetization platform built on Stacks blockchain, enabling creators to earn through micropayments and streaming tips. 💰✨

## 🚀 Features

- **🎨 Creator Registration**: Artists, writers, and content creators can register and set up their profiles
- **📝 Content Publishing**: Create paywalled content with custom pricing
- **🔓 Instant Unlock**: Viewers pay micro-amounts to unlock premium content
- **💸 Direct Microtips**: Send direct tips to your favorite creators
- **📊 Analytics**: Track earnings, content performance, and viewer engagement
- **⚡ Low Fees**: Minimal platform fees (2.5% default) for sustainable monetization

## 🛠️ Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing
- Node.js and npm/yarn

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/Mobile-First-Microtip-Creator-Paywall.git
cd Mobile-First-Microtip-Creator-Paywall

# Install dependencies
npm install

# Start Clarinet console
clarinet console
```

## 📖 Usage Guide

### For Creators 👨‍🎨

#### 1. Register as Creator
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall register-creator "YourUsername")
```

#### 2. Create Paywalled Content
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall create-content "My Amazing Article" u1000000)
```

#### 3. Update Content Pricing
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall update-content-price u1 u500000)
```

#### 4. Withdraw Earnings
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall withdraw-earnings)
```

### For Viewers 👀

#### 1. Unlock Premium Content
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall unlock-content u1)
```

#### 2. Send Microtips to Creators
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall microtip-creator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u100000)
```

### Read-Only Functions 📊

#### Check Content Access
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall has-access u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### View Creator Stats
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall get-creator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Content Information
```clarity
(contract-call? .Mobile-First-Microtip-Creator-Paywall get-content u1)
```

## 🔧 Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `register-creator` | Register as a content creator | `username: string-ascii 50` |
| `create-content` | Publish new paywalled content | `title: string-ascii 100`, `price: uint` |
| `unlock-content` | Purchase access to content | `content-id: uint` |
| `microtip-creator` | Send direct tip to creator | `creator: principal`, `amount: uint` |
| `update-content-price` | Change content pricing | `content-id: uint`, `new-price: uint` |
| `deactivate-content` | Hide content from platform | `content-id: uint` |
| `withdraw-earnings` | Withdraw accumulated earnings | None |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-creator` | Fetch creator profile | Creator details |
| `get-content` | Retrieve content information | Content metadata |
| `has-access` | Check if viewer unlocked content | Boolean |
| `get-content-stats` | View content performance | Statistics object |
| `get-creator-earnings` | Current creator balance | Earnings amount |

## 💡 Use Cases

### 🎵 Musicians
Upload exclusive tracks, behind-the-scenes content, or early releases

### ✍️ Writers  
Monetize articles, short stories, or premium newsletters

### 🎨 Digital Artists
Sell high-resolution artwork, tutorials, or design resources

### 📹 Video Creators
Gate premium video content, courses, or live streams

### 🎮 Gamers
Exclusive gameplay footage, guides, or community access

## 🏗️ Architecture

The contract uses several key data structures:

- **Creators Map**: Stores creator profiles and earnings
- **Content Map**: Contains all published content with pricing
- **Content Access Map**: Tracks viewer purchases and unlock times
- **Creator Stats Map**: Analytics and performance metrics

## 🔒 Security Features

- ✅ Owner-only administrative functions
- ✅ Access control for content management
- ✅ Secure payment processing with STX transfers
- ✅ Input validation and error handling
- ✅ Protected earnings withdrawal system

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋‍♂️ Support

Need help? Join our community:

- 💬 [Discord](https://discord.gg/your-invite)
- 🐦 [Twitter](https://twitter.com/your-handle)
- 📧 Email: support@your-platform.com

---

**Built with ❤️ on Stacks blockchain** 🌟
