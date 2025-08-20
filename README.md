# Refugee and Immigration Services Management System

A comprehensive blockchain-based system for managing refugee and immigration services, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a secure, transparent, and efficient platform for managing refugee and immigration cases, coordinating service providers, storing documents, allocating funding, and tracking integration services.

## System Architecture

The system consists of five interconnected smart contracts:

### 1. Case Management Contract (`case-management.clar`)
- **Purpose**: Core case tracking and legal status management
- **Features**:
    - Case creation and status updates
    - Legal status tracking and history
    - Case assignment to service providers
    - Priority level management
    - Outcome tracking and reporting

### 2. Service Provider Contract (`service-provider.clar`)
- **Purpose**: Manages service provider registration and coordination
- **Features**:
    - Provider registration and verification
    - Service capacity tracking
    - Performance metrics and ratings
    - Resource allocation coordination
    - Provider-case assignment management

### 3. Document Storage Contract (`document-storage.clar`)
- **Purpose**: Secure document storage and verification system
- **Features**:
    - Encrypted document hash storage
    - Document verification and authenticity checks
    - Access control and permissions
    - Document version tracking
    - Audit trail for document access

### 4. Funding Allocation Contract (`funding-allocation.clar`)
- **Purpose**: Transparent funding distribution and tracking
- **Features**:
    - Budget allocation and management
    - Funding request processing
    - Transparent expenditure tracking
    - Outcome-based funding metrics
    - Financial reporting and auditing

### 5. Integration Services Contract (`integration-services.clar`)
- **Purpose**: Community support and integration service coordination
- **Features**:
    - Integration program management
    - Community resource tracking
    - Support service coordination
    - Progress monitoring and evaluation
    - Community feedback and reporting

## Key Features

### Security & Privacy
- Blockchain-based immutable record keeping
- Encrypted document storage with hash verification
- Role-based access control
- Privacy-preserving data handling

### Transparency & Accountability
- Transparent funding allocation and usage
- Immutable audit trails for all actions
- Performance metrics and outcome tracking
- Public reporting capabilities

### Efficiency & Coordination
- Automated case assignment and routing
- Real-time status tracking and updates
- Integrated service provider coordination
- Streamlined document management

### Scalability & Integration
- Modular contract architecture
- Extensible service provider network
- Integration with external systems
- Community-driven support services

## Data Models

### Case Structure
- Case ID (unique identifier)
- Applicant information (encrypted)
- Legal status and history
- Assigned service providers
- Document references
- Priority level and urgency
- Current status and progress
- Outcome metrics

### Service Provider Structure
- Provider ID and credentials
- Service types and capacity
- Performance ratings
- Current caseload
- Resource availability
- Contact information

### Document Structure
- Document hash and metadata
- Access permissions
- Verification status
- Version history
- Related case references

### Funding Structure
- Allocation ID and amount
- Purpose and category
- Approval status
- Expenditure tracking
- Outcome measurements

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation
\`\`\`bash
# Clone the repository
git clone <repository-url>
cd refugee-immigration-services

# Install dependencies
npm install

# Run tests
npm test
\`\`\`

### Testing
The system includes comprehensive tests using Vitest:
\`\`\`bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:coverage
\`\`\`

## Usage Examples

### Creating a New Case
```clarity
(contract-call? .case-management create-case 
  {
    applicant-id: u1,
    case-type: "asylum",
    priority: u3,
    description: "Asylum application case"
  }
)
