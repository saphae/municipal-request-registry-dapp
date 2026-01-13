# Municipal Request Registry DApp

Course project repository for a blockchain-based registry that manages municipal requests using a Solidity smart contract.

## Problem
In Morocco, citizens still rely heavily on paper-based procedures when requesting official documents such as certificates of residence, family records, and civil status certificates from municipal offices. The current workflow requires applicants to physically visit multiple offices, wait in queue for manual signatures, and often bring additional supporting documents. This process creates bottlenecks, long waiting times, and risks of human error or document loss. Citizens also lack visibility into the status of their requests, which can undermine trust and enable bribery or misuse of authority. 

## Goal
Modernizing municipal document management is therefore both a social and strategic necessity. From a citizen perspective, digitalizing the process would reduce travel costs and delays, while improving transparency and traceability of decisions. At a national level, such modernization aligns with the Maroc Digital 2025 strategy, which promotes e-government services, interoperability, and data-driven decision making in public administration. A tamper-resistant, auditable, and privacy-aware document system is a concrete step toward these goals.

## Tech stack
- Ethereum
- Solidity
- Hardhat
- hardhat-deploy
- Scaffold-ETH
- Next.js
- React
- MetaMask
- Node.js
- Yarn
- Keccak-256
  
## Features
- Create and store requests immutably on-chain
- Track request status (e.g., pending/approved/rejected)
- Role-based actions (citizen/officer/admin/auditor)

## Smart Contract Summary
Main contract: `contracts/RequestRegistry.sol`
Key functions:
- `createRequest(...)` – creates a new request
- `approveRequest(id)` – approves a request
- `getRequest(id)` – returns request details

## Repository Structure
- `contracts/` – Solidity smart contracts
- `report/` – Project report (PDF)
- `slides/` – Presentation (PPTX)
- `demo/` – Demo video (MP4) [Not uploaded yet]

## How to view
1. Read the report in `report/`
2. Check the contract in `contracts/`
3. Watch the demo in `demo/` [not uploaded yet]
