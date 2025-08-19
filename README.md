# Specialty Beverage Production Tracking System

A comprehensive blockchain-based system for tracking specialty beverage production using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides end-to-end tracking for craft beer, wine, and spirits production, from ingredient sourcing to retail distribution. It ensures transparency, authenticity, and compliance throughout the entire production lifecycle.

## Features

### 🌾 Ingredient Tracking
- Source verification for hops, grains, grapes, and other raw materials
- Batch tracking with origin certificates
- Quality metrics and testing results
- Supplier authentication and ratings

### 🍺 Fermentation Management
- Process monitoring and control data
- Temperature, pH, and gravity readings
- Fermentation timeline tracking
- Quality control checkpoints

### 🏆 Authentication & Quality Control
- Digital certificates for artisanal products
- Limited edition authentication
- Quality assurance verification
- Compliance with industry standards

### 📦 Distribution & Compliance
- Supply chain transparency
- Retail compliance tracking
- Age verification for alcoholic beverages
- Distribution partner verification

### 📊 Aging & Maturation
- Barrel tracking and rotation schedules
- Environmental condition monitoring
- Maturation progress documentation
- Vintage and aging certificates

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

1. **ingredient-tracker.clar** - Manages ingredient sourcing and verification
2. **fermentation-manager.clar** - Handles fermentation processes and quality control
3. **product-authenticator.clar** - Provides authentication for artisanal products
4. **aging-tracker.clar** - Documents aging and maturation processes
5. **distribution-compliance.clar** - Manages distribution tracking and retail compliance

## Data Types

### Core Structures
- **Ingredient**: Source, quality metrics, batch information
- **Batch**: Production batch with fermentation data
- **Product**: Final product with authentication details
- **Distribution**: Supply chain and compliance records

### Quality Metrics
- Temperature ranges and monitoring
- pH levels and acidity measurements
- Alcohol content and specific gravity
- Sensory evaluation scores

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
npm install
clarinet check
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

### Adding Ingredients
```clarity
(contract-call? .ingredient-tracker add-ingredient 
  "hops" 
  "cascade-2024-batch-001" 
  u95 
  "oregon-farms")
