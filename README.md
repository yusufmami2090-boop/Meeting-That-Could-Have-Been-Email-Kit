# Meeting-That-Could-Have-Been-Email Kit

A smart contract system built with Clarity that transcodes one-hour status meetings into concise, actionable summaries. This project leverages blockchain technology to create transparency and accountability around meeting efficiency.

## Overview

The Meeting-That-Could-Have-Been-Email Kit is designed to combat meeting bloat and calendar congestion. By analyzing meeting patterns and agendas, this system helps teams identify unnecessary meetings and compress recurring syncs into more efficient communication formats.

## Features

### Agenda Vacuum Detector
Flags meetings whose primary goal is to decide what the meeting's goal should be. This contract identifies:
- Meetings without clear objectives
- Recursive agenda-setting sessions
- Time-wasting coordination overhead

### Calendar Bloat Compressor
Losslessly compresses recurring syncs into silence by:
- Identifying redundant recurring meetings
- Tracking meeting patterns and outcomes
- Suggesting alternative async communication channels

## Architecture

This project consists of two independent Clarity smart contracts:

1. **agenda-vacuum-detector.clar** - Detects and flags meetings lacking clear purpose
2. **calendar-bloat-compressor.clar** - Analyzes and optimizes recurring meeting schedules

Each contract operates independently without cross-contract calls or trait dependencies, ensuring simplicity and reliability.

## Technology Stack

- **Clarity** - Smart contract language for Stacks blockchain
- **Clarinet** - Development environment and testing framework
- **Stacks Blockchain** - Layer-1 blockchain enabling smart contracts on Bitcoin

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
git clone <repository-url>
cd Meeting-That-Could-Have-Been-Email-Kit
clarinet check
```

### Running Tests

```bash
npm test
```

### Contract Verification

```bash
clarinet check
```

## Use Cases

- **Corporate Teams** - Reduce meeting overhead and improve productivity
- **Remote Organizations** - Optimize async-first communication patterns
- **Project Management** - Track meeting efficiency metrics on-chain
- **Time Management** - Create accountability for calendar bloat

## Contract Functions

### Agenda Vacuum Detector
- Meeting registration with agenda details
- Agenda clarity scoring
- Historical tracking of meeting purposes
- Flagging mechanisms for unclear objectives

### Calendar Bloat Compressor
- Recurring meeting pattern analysis
- Compression recommendations
- Meeting outcome tracking
- Efficiency metrics calculation

## Development

The project follows a clean, modular architecture:

```
Meeting-That-Could-Have-Been-Email-Kit/
├── contracts/
│   ├── agenda-vacuum-detector.clar
│   └── calendar-bloat-compressor.clar
├── tests/
├── settings/
├── Clarinet.toml
└── package.json
```

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting pull requests.

## License

This project is open source and available under the MIT License.

## Support

For questions and support, please open an issue in the GitHub repository.

---

**Note**: This system transcodes one-hour status meetings into 2-line bullet lists, saving countless hours of productivity.
