import '../models/firestore_schema.dart';

class LessonService {
  /// Get sample lessons with actual content
  static List<DetailedLessonDocument> getSampleLessons() {
    final now = DateTime.now();
    
    return [
      DetailedLessonDocument(
        id: 'solana-accounts-intro',
        title: 'Understanding Solana Accounts',
        description: 'Learn the fundamental concept of accounts in Solana and how they differ from other blockchains.',
        content: '''
# Understanding Solana Accounts

## What are Accounts?

In Solana, everything is an account. Unlike other blockchains where you have separate concepts for addresses, contracts, and storage, Solana uses a unified account model.

## Key Concepts

### Account Types
1. **System Accounts**: Basic accounts that can hold SOL
2. **Program Accounts**: Executable code (smart contracts)
3. **Data Accounts**: Store data for programs

### Account Properties
- **Address**: Unique identifier (public key)
- **Owner**: Program that owns the account
- **Lamports**: Balance in SOL (1 SOL = 1 billion lamports)
- **Data**: Raw bytes stored in the account
- **Executable**: Whether the account can execute code

## Why This Matters

Solana's account model enables:
- **Parallel Execution**: Multiple transactions can run simultaneously
- **Low Fees**: Efficient resource management
- **High Throughput**: Optimized for speed

## Next Steps

In the next lesson, we'll explore how to create and interact with accounts using Rust programs.
        ''',
        type: 'read',
        xpReward: 50,
        durationMinutes: 15,
        difficulty: 'Beginner',
        difficultyColor: '#10B981',
        tags: ['accounts', 'fundamentals', 'blockchain'],
        createdAt: now,
        updatedAt: now,
      ),
      
      DetailedLessonDocument(
        id: 'solana-programs-basics',
        title: 'Solana Programs Fundamentals',
        description: 'Understand how Solana programs work and how to structure your first program.',
        content: '''
# Solana Programs Fundamentals

## What is a Solana Program?

A Solana program is executable code deployed to the blockchain. Think of it as a smart contract, but with some key differences from Ethereum.

## Program Structure

### Entry Point
Every Solana program has an entry point function that processes instructions:

```rust
use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    pubkey::Pubkey,
};

entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    // Your program logic here
    Ok(())
}
```

## Key Components

### 1. Program ID
- Unique identifier for your program
- Generated when you deploy

### 2. Accounts
- Programs operate on accounts, not storage
- Each account has an owner (your program)

### 3. Instructions
- Commands sent to your program
- Include account references and data

## Best Practices

1. **Validate Accounts**: Always check account ownership
2. **Handle Errors**: Use proper error handling
3. **Optimize for Fees**: Minimize account operations
4. **Security First**: Validate all inputs

## Common Patterns

### State Management
- Use data accounts to store program state
- Implement proper serialization/deserialization

### Cross-Program Invocation
- Call other programs from your program
- Useful for composability

Ready to write your first program? Let's move to the IDE!
        ''',
        type: 'ide',
        ideTemplate: '''// Welcome to Solana Programming!
// This is your first Solana program

use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    pubkey::Pubkey,
    msg,
};

// This is the entry point of your program
entrypoint!(process_instruction);

// This function processes each instruction sent to your program
pub fn process_instruction(
    program_id: &Pubkey,        // Your program's unique ID
    accounts: &[AccountInfo],   // Accounts involved in this instruction
    instruction_data: &[u8],    // Data sent with the instruction
) -> ProgramResult {
    // Log a message to help with debugging
    msg!("Hello, Solana!");
    
    // TODO: Add your program logic here
    // For now, we'll just return success
    
    Ok(())
}

// Helper function example
fn validate_accounts(accounts: &[AccountInfo]) -> ProgramResult {
    // TODO: Add validation logic
    Ok(())
}''',
        xpReward: 75,
        durationMinutes: 20,
        difficulty: 'Beginner',
        difficultyColor: '#10B981',
        tags: ['programs', 'rust', 'basics'],
        createdAt: now,
        updatedAt: now,
      ),
      
      DetailedLessonDocument(
        id: 'solana-transactions',
        title: 'Understanding Solana Transactions',
        description: 'Deep dive into Solana transaction structure, fees, and optimization.',
        content: '''
# Understanding Solana Transactions

## Transaction Structure

A Solana transaction consists of:
1. **Message**: Contains instructions and metadata
2. **Signatures**: Cryptographic signatures from signers

## Transaction Components

### Message Header
- **Num Required Signatures**: How many signatures needed
- **Num Read-only Signatures**: Read-only signer accounts
- **Num Read-only Accounts**: Read-only non-signer accounts

### Instructions
Each instruction contains:
- **Program ID**: Which program to execute
- **Accounts**: Accounts involved in the instruction
- **Data**: Instruction-specific data

## Transaction Fees

### Fee Calculation
- Base fee: 5,000 lamports per signature
- Additional fees for compute units
- Priority fees for faster processing

### Fee Optimization
1. **Batch Instructions**: Combine multiple operations
2. **Account Reuse**: Minimize account references
3. **Compute Optimization**: Write efficient code

## Transaction Lifecycle

1. **Creation**: Client creates transaction
2. **Signing**: Required signatures added
3. **Submission**: Sent to cluster
4. **Processing**: Validators execute
5. **Confirmation**: Transaction finalized

## Best Practices

### Performance
- Use lookup tables for large account sets
- Optimize compute unit usage
- Consider parallel execution

### Security
- Validate all inputs
- Check account ownership
- Handle edge cases

### User Experience
- Provide clear error messages
- Estimate fees accurately
- Handle failures gracefully

## Common Patterns

### Atomic Operations
- Multiple instructions in one transaction
- All succeed or all fail

### Cross-Program Invocation
- Call other programs from your program
- Maintain atomicity across programs

Understanding transactions is crucial for building efficient Solana applications!
        ''',
        type: 'read',
        xpReward: 100,
        durationMinutes: 25,
        difficulty: 'Intermediate',
        difficultyColor: '#F59E0B',
        tags: ['transactions', 'fees', 'optimization'],
        createdAt: now,
        updatedAt: now,
      ),
      
      DetailedLessonDocument(
        id: 'token-program-basics',
        title: 'Solana Token Program',
        description: 'Learn how to work with tokens using Solana\'s Token Program.',
        content: '''
# Solana Token Program

## Introduction

The Token Program is Solana's standard for creating and managing tokens. It's similar to ERC-20 on Ethereum but with some key advantages.

## Key Concepts

### Token Mint
- Creates new tokens
- Defines token properties (decimals, supply)
- Managed by mint authority

### Token Account
- Holds tokens for a user
- Associated with a mint
- Has a balance and owner

### Associated Token Account (ATA)
- Standard way to create token accounts
- Deterministic address based on owner and mint
- Recommended for most use cases

## Common Operations

### Creating a Token
1. Create mint account
2. Set mint authority
3. Mint initial supply

### Transferring Tokens
1. Get source and destination token accounts
2. Create transfer instruction
3. Submit transaction

### Burning Tokens
1. Get token account
2. Create burn instruction
3. Reduce total supply

## Code Examples

### Creating a Mint
```rust
use spl_token::instruction as token_instruction;

let create_mint_ix = token_instruction::initialize_mint(
    &token_program_id,
    &mint_pubkey,
    &mint_authority,
    None, // freeze authority
    9,    // decimals
)?;
```

### Transferring Tokens
```rust
let transfer_ix = token_instruction::transfer(
    &token_program_id,
    &source_token_account,
    &destination_token_account,
    &owner,
    &[&owner],
    amount,
)?;
```

## Best Practices

### Security
- Validate token accounts
- Check mint authority
- Handle insufficient funds

### Performance
- Use batch operations
- Cache account info
- Optimize for parallel execution

### User Experience
- Provide clear error messages
- Show token balances
- Handle edge cases

## Integration Patterns

### With Custom Programs
- Use CPI to call token program
- Maintain atomicity
- Handle errors properly

### Frontend Integration
- Use @solana/web3.js
- Handle wallet connections
- Manage transaction states

Ready to work with tokens? Let's build a token transfer program!
        ''',
        type: 'ide',
        ideTemplate: '''// Solana Token Transfer Program
// This program demonstrates token operations

use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    pubkey::Pubkey,
    program_error::ProgramError,
    msg,
};
use spl_token::{
    instruction as token_instruction,
    state::Account as TokenAccount,
};

entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    msg!("Token Transfer Program");
    
    // Parse accounts
    let accounts_iter = &mut accounts.iter();
    let token_program = next_account_info(accounts_iter)?;
    let source_token_account = next_account_info(accounts_iter)?;
    let destination_token_account = next_account_info(accounts_iter)?;
    let owner = next_account_info(accounts_iter)?;
    
    // Parse instruction data (amount)
    let amount = u64::from_le_bytes(
        instruction_data[0..8].try_into().map_err(|_| ProgramError::InvalidInstructionData)?
    );
    
    msg!("Transferring {} tokens", amount);
    
    // Create transfer instruction
    let transfer_ix = token_instruction::transfer(
        &token_program.key,
        &source_token_account.key,
        &destination_token_account.key,
        &owner.key,
        &[&owner.key],
        amount,
    )?;
    
    // Execute the transfer
    // Note: In a real program, you would use invoke or invoke_signed
    // This is a simplified example
    
    msg!("Transfer completed successfully!");
    
    Ok(())
}

// Helper function to get next account
fn next_account_info<'a>(
    accounts_iter: &mut std::slice::Iter<'a, AccountInfo>,
) -> Result<AccountInfo<'a>, ProgramError> {
    accounts_iter.next().ok_or(ProgramError::NotEnoughAccountKeys)
}''',
        xpReward: 150,
        durationMinutes: 30,
        difficulty: 'Intermediate',
        difficultyColor: '#F59E0B',
        tags: ['tokens', 'spl-token', 'transfers'],
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }

  /// Get a lesson by ID
  static DetailedLessonDocument? getLessonById(String id) {
    return getSampleLessons().firstWhere(
      (lesson) => lesson.id == id,
      orElse: () => throw Exception('Lesson not found'),
    );
  }

  /// Get lessons by type
  static List<DetailedLessonDocument> getLessonsByType(String type) {
    return getSampleLessons().where((lesson) => lesson.type == type).toList();
  }

  /// Get lessons by difficulty
  static List<DetailedLessonDocument> getLessonsByDifficulty(String difficulty) {
    return getSampleLessons().where((lesson) => lesson.difficulty == difficulty).toList();
  }
}
