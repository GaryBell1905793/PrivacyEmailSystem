# Privacy Email System

A secure and private email system powered by FHEVM (Fully Homomorphic Encryption Virtual Machine) technology. This project enables users to send encrypted emails while maintaining complete privacy of message content and recipient information.

## Features

- 🔒 **End-to-End Encryption**: Messages are encrypted using FHE technology
- 🛡️ **Privacy Protection**: Recipient addresses and content remain private
- 🌐 **Decentralized**: Built on blockchain technology
- 👥 **Universal Access**: All wallet addresses can participate
- 📱 **Modern UI**: Beautiful and responsive user interface
- ⚡ **Fast & Efficient**: Optimized for performance

## Technology Stack

- **Smart Contract**: Solidity with FHEVM integration
- **Frontend**: React with Vite
- **Blockchain**: Ethereum (Sepolia testnet)
- **Encryption**: FHEVM Solidity library

## Project Structure

```
zama8/
├── contracts/           # Smart contract code
│   ├── contracts/      # Solidity contracts
│   ├── scripts/        # Deployment scripts
│   └── package.json    # Contract dependencies
├── frontend/           # React frontend application
│   ├── src/           # Source code
│   ├── public/        # Static assets
│   └── package.json   # Frontend dependencies
└── README.md          # This file
```

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd zama8
   ```

2. **Install dependencies**
   ```bash
   npm run install:all
   ```

3. **Configure environment**
   ```bash
   cd contracts
   cp env.example .env
   # Edit .env with your Sepolia RPC URL and private key
   ```

## Usage

### Smart Contract Deployment

1. **Compile contracts**
   ```bash
   npm run build:contracts
   ```

2. **Deploy to Sepolia testnet**
   ```bash
   npm run deploy:contracts
   ```

3. **Update contract address**
   - Copy the deployed contract address
   - Update `CONTRACT_ADDRESS` in `frontend/src/config/contracts.js`

### Frontend Development

1. **Start development server**
   ```bash
   npm run dev:frontend
   ```

2. **Build for production**
   ```bash
   npm run build:frontend
   ```

## Smart Contract Functions

### Core Functions

- `sendEncryptedEmail()` - Send encrypted email using FHE
- `sendPlainEmail()` - Send plaintext email (demo mode)
- `markAsRead()` - Mark email as read
- `deleteEmail()` - Delete email
- `getUserEmails()` - Get user's received emails
- `getSentEmails()` - Get user's sent emails

### View Functions

- `getEmailDetails()` - Get email metadata
- `getTotalEmails()` - Get total email count

## Security Features

- **FHE Encryption**: Message content encrypted using FHEVM
- **Access Control**: Only authorized users can access encrypted content
- **Privacy Protection**: Recipient information protected
- **State Management**: Secure email state transitions

## Demo Mode

The application includes a demo mode for testing purposes:

- Set `IS_DEMO = true` in `frontend/src/config/app.js`
- Uses plaintext email sending for easy testing
- Production mode requires FHEVM SDK integration

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the repository.

## Acknowledgments

- Built with [FHEVM](https://docs.zama.ai/protocol/zama-protocol-litepaper) technology
- Inspired by Zama's privacy-preserving solutions
- Uses modern React and Ethereum development tools
