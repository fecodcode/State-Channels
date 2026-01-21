# State-Channels

A comprehensive off-chain scaling solution for Stacks that enables instant, low-cost transactions through payment channels and state channel networks. Built to handle micropayments and high-frequency interactions without touching the blockchain for every transaction.

## The Channel Problem

On-chain transactions are slow and expensive. Every payment needs block confirmation and pays network fees. This makes micropayments economically impossible - you can't pay 1 cent when the transaction fee is 10 cents. Applications that need thousands of transactions per second can't run on-chain. We need a way to transact instantly without blockchain overhead while maintaining security.

## What This Framework Provides

State Channels brings instant transactions to Stacks:

- **Payment channel networks** for direct peer-to-peer transfers
- **Multi-party channels** supporting multiple participants
- **Off-chain settlement** with on-chain dispute resolution
- **Dispute mechanisms** protecting against channel fraud
- **Rebalancing algorithms** optimizing channel liquidity
- **Liquidity management** ensuring payment routing works
- **Atomic multi-hop payments** across channel networks
- **Monitoring systems** tracking channel health and capacity

## Current Status

**Phase 1: Payment Channel Networks** ✅

The foundation works. A complete payment channel implementation where two parties lock funds on-chain then transact instantly off-chain by exchanging signed state updates. Channels stay open indefinitely with instant finality and zero fees per transaction. Either party can close cooperatively or unilaterally with fraud protection.

## Installation

### Prerequisites

- Node.js v18 or higher
- Clarinet 3.7.0
- Redis (for channel state)
- npm or yarn
- Git

### Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/state-channels.git
cd state-channels

# Install dependencies
npm install

# Setup channel state storage
npm run setup-redis

# Configure channel parameters
cp config.example.js config.js

# Verify installation
clarinet check

# Run tests
npm test
```

## Quick Start

```javascript
import { PaymentChannel } from './lib/payment-channel';

// Open a channel
const channel = await PaymentChannel.open({
  counterparty: recipientAddress,
  deposit: 10000,  // your deposit
  timeout: 1008    // blocks
});

// Send instant payment
await channel.send({
  amount: 100,
  nonce: 1
});

// Receive payment update
await channel.receive(signedUpdate);

// Close channel cooperatively
await channel.close();
```

## Project Structure

```
state-channels/
├── contracts/
│   ├── payment-channel.clar      # Payment channel contract
│   ├── channel-factory.clar      # Channel creation (coming soon)
│   └── tests/
│       └── channel_test.ts       # Contract tests
├── lib/
│   ├── payment-channel.js        # Channel management
│   ├── state-manager.js          # Off-chain state
│   └── dispute-handler.js        # Challenge resolution
├── network/
│   ├── router.js                 # Multi-hop routing
│   └── rebalancer.js             # Liquidity management
├── examples/
│   ├── simple-payment.js         # Basic channel usage
│   └── multi-hop.js              # Network payments
├── tests/
│   └── channel.test.js           # Integration tests
├── Clarinet.toml
├── package.json
└── README.md
```

## Configuration

Configure channel parameters in `channel.config.js`:

```javascript
module.exports = {
  channel: {
    defaultTimeout: 1008,         // blocks for disputes
    minDeposit: 1000,             // minimum channel size
    maxDeposit: 1000000,          // maximum channel size
    disputePeriod: 288            // blocks to respond
  },
  network: {
    routingFee: 0.001,            // percentage per hop
    maxHops: 6,                   // maximum route length
    minChannelSize: 5000          // for routing
  },
  rebalancing: {
    targetRatio: 0.5,             // ideal balance ratio
    rebalanceThreshold: 0.2,      // trigger rebalance
    circularRebalance: true       // enable circular rebalancing
  }
};
```

## Development Roadmap

### Phase 1: Foundation (Current)
- [x] Payment channel networks
- [ ] Multi-party state channels
- [ ] Off-chain transaction settlement

### Phase 2: Advanced Features
- [ ] Dispute resolution mechanisms
- [ ] Channel rebalancing algorithms
- [ ] Liquidity management

### Phase 3: Network Layer
- [ ] Atomic multi-hop payments
- [ ] Channel monitoring systems
- [ ] Advanced routing algorithms

## Features in Detail

### Payment Channel Lifecycle

```
OPEN → OPERATING → CLOSING → CLOSED
  ↓        ↓           ↓
FUND   TRANSACT    SETTLE
```

### Channel States

1. **Opening**: Parties lock funds on-chain
2. **Operating**: Exchange signed updates off-chain
3. **Cooperative Close**: Both agree on final state
4. **Unilateral Close**: One party exits with latest state
5. **Dispute**: Challenge invalid close attempts

### Security Model

- Funds locked in smart contract
- Each update signed by both parties
- Latest valid state always wins
- Fraud provable on-chain
- Timeouts protect against unresponsive parties

## Running Channels

```bash
# Start channel node
npm run node:start

# Open a channel
npm run channel:open

# Send payment
npm run channel:send

# Check channel state
npm run channel:status

# Close channel
npm run channel:close

# Monitor network
npm run network:monitor
```

## API Reference

### Payment Channel Contract

```clarity
;; Open channel
(contract-call? .payment-channel open-channel
  counterparty
  deposit
  timeout)

;; Update state
(contract-call? .payment-channel update-state
  channel-id
  nonce
  balance-a
  balance-b
  signature)

;; Close cooperatively
(contract-call? .payment-channel cooperative-close
  channel-id
  final-balance-a
  final-balance-b
  signature-a
  signature-b)

;; Challenge close
(contract-call? .payment-channel challenge-close
  channel-id
  newer-state
  signature)
```

### JavaScript SDK

```javascript
// Open channel
const channel = await Channel.open(params);

// Send payment
await channel.send(amount);

// Get balance
const balance = await channel.getBalance();

// Close channel
await channel.close();

// Monitor status
channel.on('update', (state) => console.log(state));
```

## Architecture

Channel components work together:

1. **Contract Layer**: On-chain fund custody and disputes
2. **State Layer**: Off-chain state updates
3. **Network Layer**: Multi-hop payment routing
4. **Rebalancing Layer**: Liquidity optimization
5. **Monitoring Layer**: Health tracking

## Usage Examples

### Opening a Payment Channel

```javascript
const channel = new PaymentChannel();

// Party A opens channel
const channelId = await channel.open({
  counterparty: partyB,
  myDeposit: 5000,
  theirDeposit: 5000,
  timeout: 1008
});

// Party B confirms and deposits
await channel.confirmOpen(channelId);

console.log(`Channel opened: ${channelId}`);
console.log(`Total capacity: 10000`);
```

### Making Instant Payments

```javascript
// Send payment (instant, off-chain)
const payment = await channel.send({
  amount: 100,
  recipient: partyB
});

// State updated locally, no blockchain interaction
console.log(`Payment sent: ${payment.amount}`);
console.log(`New balance: ${payment.newBalance}`);
console.log(`Confirmation: instant`);
console.log(`Fee: 0`);

// Recipient receives signed update
const received = await channel.receive(payment.signedState);
console.log(`Payment received: ${received.amount}`);
```

### Multi-Hop Payments

```javascript
// Payment routing through network
const route = await network.findRoute({
  from: alice,
  to: charlie,
  amount: 500
});

console.log(`Route: ${route.path.join(' → ')}`);
console.log(`Total fee: ${route.totalFee}`);

// Execute atomic multi-hop payment
const payment = await network.sendMultiHop({
  route: route,
  amount: 500
});

// All hops succeed or entire payment fails
if (payment.success) {
  console.log('Payment completed atomically');
} else {
  console.log('Payment failed, no state changed');
}
```

### Cooperative Channel Close

```javascript
// Both parties agree to close
const finalState = await channel.proposeClose({
  finalBalanceA: 6000,
  finalBalanceB: 4000
});

// Counterparty signs agreement
await channel.acceptClose(finalState);

// Submit to chain (single transaction)
await channel.executeClose();

console.log('Channel closed cooperatively');
console.log('Final settlement on-chain');
```

### Handling Disputes

```javascript
// Party B tries to close with old state
const closeAttempt = await channel.detectFraud({
  channelId: channelId,
  claimedNonce: 5,
  actualNonce: 10
});

if (closeAttempt.isFraud) {
  // Submit newer state to challenge
  const challenge = await channel.challenge({
    channelId: channelId,
    newerState: currentState,
    proof: signedUpdate
  });
  
  console.log('Fraud detected and challenged');
  console.log('Malicious party loses funds');
}
```

### Rebalancing Channels

```javascript
const rebalancer = new ChannelRebalancer();

// Check if rebalancing needed
const status = await rebalancer.analyze({
  channels: myChannels
});

if (status.needsRebalancing) {
  // Circular rebalancing without on-chain transactions
  const plan = await rebalancer.createPlan({
    channels: status.imbalancedChannels,
    method: 'circular'
  });
  
  console.log(`Rebalancing ${plan.channels.length} channels`);
  
  // Execute rebalancing payments
  await rebalancer.execute(plan);
  
  console.log('Channels rebalanced');
  console.log('All operations off-chain');
}
```

### Monitoring Channel Health

```javascript
const monitor = new ChannelMonitor();

// Track channel capacity
monitor.watch(channelId, {
  onLowCapacity: (channel) => {
    console.log(`Low capacity: ${channel.availableBalance}`);
    rebalancer.scheduleRebalance(channel);
  },
  
  onInactive: (channel) => {
    console.log(`Channel inactive for ${channel.idleTime}s`);
    channel.proposeClose();
  },
  
  onDispute: (channel) => {
    console.log('Dispute detected!');
    channel.submitLatestState();
  }
});

// Network-wide statistics
const stats = await monitor.getNetworkStats();
console.log(`Active channels: ${stats.activeChannels}`);
console.log(`Total capacity: ${stats.totalCapacity}`);
console.log(`Routing success rate: ${stats.routingSuccessRate}%`);
```

## Security Considerations

### Before Using Channels

- Understand the timeout mechanics
- Keep private keys secure
- Monitor channel state actively
- Have on-chain funds for disputes
- Back up channel states regularly

### Best Practices

- Always verify counterparty signatures
- Store all state updates securely
- Monitor for unilateral close attempts
- Keep channels funded for disputes
- Use timeouts appropriate for your risk tolerance

### Common Risks

- **Counterparty offline**: Can't update state or close cooperatively
- **State loss**: Losing latest state means potential fund loss
- **Timeout expiry**: Must respond to disputes within timeout
- **Routing failures**: Multi-hop payments may not find routes
- **Channel exhaustion**: Running out of capacity blocks payments

## Channel Economics

### Cost Comparison

```javascript
// On-chain transaction
onChainCost = networkFee + congestionPremium
// Typical: 0.01 - 1 STX per transaction

// Channel payment
channelCost = 0  // instant, free, unlimited
// Plus: one-time channel open/close costs

// Break-even point: ~20 transactions
```

### Network Fees

```javascript
// Multi-hop routing fees
routingFee = baseAmount * (feeRate ^ numHops)
// Typical: 0.1% - 0.5% per hop

// Rebalancing costs
rebalancingCost = circularFees || onChainSwapFees
// Varies by method and liquidity
```

## Testing Strategy

```bash
# Unit tests for channel logic
npm run test:channels

# Integration tests for network
npm run test:network

# Dispute resolution testing
npm run test:disputes

# Performance benchmarks
npm run test:performance

# Full test suite
npm test
```

## Performance Metrics

Expected performance:
- Payment confirmation: < 100ms
- Channel open time: 1-2 blocks (~10-20 min)
- Channel close time: 1 block (~10 min)
- Throughput: Unlimited (off-chain)
- Cost per payment: $0

## Troubleshooting

**Channel won't open**: Check both parties have sufficient deposits

**Payment failed**: Verify channel has capacity and is active

**Can't close cooperatively**: Use unilateral close with timeout

**Routing failure**: Check network liquidity and connectivity

**Dispute not resolving**: Verify you submitted latest valid state

## Contributing

Help build channel infrastructure:

1. Fork the repository
2. Create feature branch (`git checkout -b feature/multi-party-channels`)
3. Write comprehensive tests
4. Document security implications
5. Commit changes (`git commit -m 'Add multi-party channel support'`)
6. Push to branch (`git push origin feature/multi-party-channels`)
7. Open a Pull Request

Channel features need extensive dispute testing. Include attack scenarios.

## Deployment Checklist

- [ ] Audit channel contracts
- [ ] Test dispute mechanisms thoroughly
- [ ] Verify timeout parameters
- [ ] Set up monitoring infrastructure
- [ ] Document emergency procedures
- [ ] Test on testnet for 30+ days
- [ ] Deploy with conservative timeouts
- [ ] Plan gradual network rollout

## License

MIT License - See LICENSE file for details

## Support

Get channel help:
- Open issues on GitHub
- Check /docs for guides
- Review examples directory
- Join channel operator community

## Acknowledgments

Built with Clarinet 3.7.0 for the Stacks blockchain. Implements payment channel patterns proven in Lightning Network and adapted for Stacks smart contracts.
