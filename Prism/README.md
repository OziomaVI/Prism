# Prism - Collective Intelligence Platform

Prism is a decentralized consensus-building platform built on Bitcoin through Stacks, enabling collaborative decision-making and distributed intelligence for organizations and communities.

## Overview

Prism harnesses collective wisdom through a credibility-weighted signaling system. Participants build credibility through meaningful contributions, and this credibility determines their influence in shaping organizational initiatives and decisions.

## Features

### 🧠 Initiative System
- **Launch Initiatives**: Participants can create initiatives for strategic, operational, or resource allocation decisions
- **Credibility-Weighted Signals**: Signaling power is determined by participant credibility earned through engagement
- **Consensus Windows**: All initiatives have defined consensus-building periods (~1 week by default)
- **Transparent Intelligence**: All signals and outcomes are publicly visible on-chain

### 👥 Participant Profiles & Credibility
- **Profile Establishment**: Participants register with aliases and professional summaries
- **Credibility System**: Earn credibility through signaling, sharing insights, and community resonance
- **Intelligence Tracking**: Track participant contributions and collaborative impact

### 💡 Collective Intelligence
- **Insight Sharing**: Contribute knowledge and perspectives related to initiatives or organizational topics
- **Resonance Mechanism**: Show appreciation for valuable insights through resonance signals
- **Initiative Linking**: Connect insights directly to specific initiatives for context

## Smart Contract Functions

### Core Functions

#### Participant Management
- `establish-profile(alias, summary)` - Register as a platform participant
- `get-participant-profile(participant)` - Retrieve participant profile information
- `get-participant-credibility(participant)` - Check participant's credibility score

#### Initiative System
- `launch-initiative(topic, rationale, domain)` - Create a new initiative
- `send-signal(initiative-id, signal)` - Send support/dissent signal on an initiative
- `get-initiative(initiative-id)` - Retrieve initiative details
- `get-signal-record(initiative-id, participant)` - Check how someone signaled

#### Collective Intelligence Features
- `share-insight(insight, linked-initiative)` - Publish collective knowledge
- `resonate-with-insight(insight-id)` - Show appreciation for insights
- `get-insight(insight-id)` - Retrieve insight information

### Administrative Functions
- `adjust-credibility-threshold(amount)` - Modify minimum credibility needed for initiatives
- `adjust-consensus-window(blocks)` - Change consensus-building duration
- `seed-credibility(amount)` - Bootstrap initial credibility (moderator only)

## Getting Started

### Prerequisites
- Stacks wallet (like Leather or Xverse)
- STX tokens for transaction fees

### Deployment
1. Deploy the contract to Stacks blockchain
2. Initialize platform with `seed-credibility`
3. Configure credibility thresholds and consensus windows as needed

### Usage Flow
1. **Join Platform**: Call `establish-profile` with your desired alias and summary
2. **Build Credibility**: Share insights, resonate with content, and engage meaningfully
3. **Launch Initiatives**: Once you have sufficient credibility, create initiatives using `launch-initiative`
4. **Signal Consensus**: Participate in collective decision-making through `send-signal`
5. **Expand Influence**: Continue contributing to increase your signaling power

## Technical Details

### Credibility Economics
- New participants start with 10 credibility points
- Signaling on initiatives: +1 credibility
- Sharing insights: +2 credibility
- Receiving insight resonance: +1 credibility (to contributor)

### Initiative Domains
- **strategy**: Long-term planning and directional decisions
- **operations**: Day-to-day processes and workflow improvements
- **resources**: Budget allocation and resource distribution decisions

### Security Features
- Duplicate signal prevention
- Time-based consensus deadlines
- Credibility-gated initiative creation
- Access control for administrative functions

## Error Codes
- `400`: Permission denied (unauthorized action)
- `401`: Initiative not found
- `402`: Participant has already signaled on this initiative
- `403`: Consensus window has closed
- `404`: Insufficient credibility to create initiative
- `405`: Invalid duration specified
- `406`: Participant profile required
- `407`: Insight not found

## Contributing

Prism thrives on collective intelligence. Engage by:
- Creating thoughtful initiatives
- Participating in consensus building
- Sharing valuable insights
- Building credibility through consistent meaningful participation
