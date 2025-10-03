import '../models/firestore_schema.dart';

/// Sample lesson data for MVP
class SampleLessons {
  static List<CourseDocument> getCourses() {
    return [
      CourseDocument(
        id: 'solana-fundamentals',
        title: 'Solana Fundamentals',
        description: 'Learn the basics of Solana blockchain development',
        difficulty: 'beginner',
        coverUrl: 'assets/images/solana-fundamentals.jpg',
        lessonIds: [
          'accounts-types',
          'programs-basics',
          'transactions',
          'hello-world-program',
        ],
        totalXpReward: 400,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  static List<LessonDocument> getLessons() {
    return [
      // Lesson 1: Accounts Types
      LessonDocument(
        id: 'accounts-types',
        courseId: 'solana-fundamentals',
        title: 'Accounts Types',
        contentMarkdown: '''
# Understanding Solana Accounts

Solana uses an account-based model where all data is stored in accounts. Let's explore the different types of accounts:

## Account Types

### 1. **System Accounts**
- Owned by the System Program
- Used for basic operations like creating accounts
- Example: Your wallet account

### 2. **Program Accounts**
- Owned by specific programs
- Store program-specific data
- Example: Token accounts, NFT metadata

### 3. **Data Accounts**
- Store arbitrary data
- Can be owned by programs or users
- Example: User profiles, game state

## Key Concepts

- **Account Size**: Accounts have a fixed size allocated when created
- **Lamports**: The smallest unit of SOL (like satoshis in Bitcoin)
- **Rent**: Accounts must maintain a minimum balance to stay alive
- **Ownership**: Each account has an owner program that controls access

## Try It Out

In the IDE below, you'll create your first Solana program that interacts with accounts!
        ''',
        type: 'read',
        xpReward: 50,
        durationMinutes: 15,
        difficulty: 'beginner',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Lesson 2: Programs Basics
      LessonDocument(
        id: 'programs-basics',
        courseId: 'solana-fundamentals',
        title: 'Programs Basics',
        contentMarkdown: '''
# Solana Programs

Programs in Solana are similar to smart contracts in other blockchains, but they're more powerful and efficient.

## What are Programs?

Programs are executable code that run on the Solana blockchain. They:
- Process instructions
- Manage account data
- Can call other programs
- Are stateless (data is stored in accounts)

## Program Structure

Every Solana program has:
1. **Entry Point**: Where execution begins
2. **Instruction Processing**: Logic for handling different instructions
3. **Account Validation**: Ensuring accounts are valid
4. **State Updates**: Modifying account data

## Program Types

### 1. **Native Programs**
- Built into the Solana runtime
- Examples: System Program, Token Program

### 2. **BPF Programs**
- Written in Rust, C, or C++
- Compiled to BPF bytecode
- Most common type for custom programs

## Security Model

- Programs are immutable once deployed
- All state is stored in accounts
- Programs can only modify accounts they own
- Cross-program invocation is supported

## Next Steps

Ready to write your first program? Let's dive into the IDE!
        ''',
        type: 'read',
        xpReward: 50,
        durationMinutes: 20,
        difficulty: 'beginner',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Lesson 3: Transactions
      LessonDocument(
        id: 'transactions',
        courseId: 'solana-fundamentals',
        title: 'Understanding Transactions',
        contentMarkdown: '''
# Solana Transactions

Transactions are how users interact with programs on Solana. They're fast, cheap, and can contain multiple instructions.

## Transaction Structure

A Solana transaction contains:
- **Signatures**: Cryptographic signatures from signers
- **Message**: The actual transaction data
- **Instructions**: What the transaction should do

## Instruction Components

Each instruction has:
- **Program ID**: Which program to call
- **Accounts**: Which accounts to use
- **Data**: Instruction-specific data

## Transaction Lifecycle

1. **Creation**: Client creates transaction with instructions
2. **Signing**: Required signatures are added
3. **Submission**: Sent to the network
4. **Processing**: Validators execute the transaction
5. **Confirmation**: Transaction is confirmed on-chain

## Fees and Priority

- **Base Fee**: 5,000 lamports per signature
- **Priority Fees**: Optional fees for faster processing
- **Compute Units**: Each instruction has a compute budget

## Best Practices

- Batch multiple instructions in one transaction
- Use priority fees for time-sensitive operations
- Validate accounts before processing
- Handle errors gracefully

## Try It Out

Let's create a transaction in the IDE below!
        ''',
        type: 'read',
        xpReward: 75,
        durationMinutes: 25,
        difficulty: 'intermediate',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Lesson 4: Hello World Program (IDE Lesson)
      LessonDocument(
        id: 'hello-world-program',
        courseId: 'solana-fundamentals',
        title: 'Hello World Program',
        contentMarkdown: '''
# Your First Solana Program

Welcome to your first hands-on Solana programming lesson! You'll write a simple "Hello World" program that demonstrates the basic structure of a Solana program.

## What You'll Learn

- Basic program structure
- Entry point function
- Account validation
- Instruction processing
- Error handling

## Program Requirements

Your program should:
1. Accept a greeting message
2. Validate the accounts provided
3. Return a success result
4. Handle errors appropriately

## Starter Code

The IDE below contains starter code for a basic Solana program. Your task is to:

1. **Complete the instruction processing logic**
2. **Add proper account validation**
3. **Implement error handling**
4. **Test your program**

## Success Criteria

Your program passes when:
- ✅ All accounts are properly validated
- ✅ Instruction data is correctly processed
- ✅ Program returns success for valid inputs
- ✅ Appropriate errors are returned for invalid inputs

## Tips

- Use `msg!` macro for debugging
- Validate account ownership
- Check account data length
- Return meaningful error messages

Good luck! 🚀
        ''',
        type: 'ide',
        ideTemplate: '''use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    msg,
    pubkey::Pubkey,
};

entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    msg!("Hello from your first Solana program!");
    
    // TODO: Add account validation
    // TODO: Process instruction data
    // TODO: Implement your logic here
    
    // For now, just return success
    Ok(())
}''',
        ideTests: '''// Test cases for Hello World Program
// These will be run automatically when you submit your code

#[cfg(test)]
mod tests {
    use super::*;
    use solana_program_test::*;
    use solana_sdk::{
        account::Account,
        instruction::{AccountMeta, Instruction},
        pubkey::Pubkey,
        signature::{Keypair, Signer},
        transaction::Transaction,
    };

    #[tokio::test]
    async fn test_hello_world_program() {
        // Test 1: Basic functionality
        // Your program should accept a greeting message and return success
        
        // Test 2: Account validation
        // Your program should validate that accounts are provided correctly
        
        // Test 3: Error handling
        // Your program should return appropriate errors for invalid inputs
        
        // TODO: Implement actual test cases
        assert!(true, "Implement your tests here");
    }
}''',
        xpReward: 100,
        durationMinutes: 30,
        difficulty: 'beginner',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }

  static List<Map<String, dynamic>> getQuizzes() {
    return [
      {
        'id': 'accounts-quiz',
        'lessonId': 'accounts-types',
        'title': 'Accounts Types Quiz',
        'questions': [
          {
            'id': 'q1',
            'question': 'What is the smallest unit of SOL?',
            'options': ['Lamport', 'Wei', 'Satoshi', 'Gwei'],
            'correct': 0,
            'explanation': 'Lamports are the smallest unit of SOL, similar to how satoshis are the smallest unit of Bitcoin.'
          },
          {
            'id': 'q2',
            'question': 'Who owns system accounts?',
            'options': ['Users', 'System Program', 'Token Program', 'No one'],
            'correct': 1,
            'explanation': 'System accounts are owned by the System Program, which handles basic operations like account creation.'
          },
          {
            'id': 'q3',
            'question': 'What happens if an account doesn\'t maintain minimum balance?',
            'options': ['It gets frozen', 'It gets deleted', 'It gets transferred', 'Nothing'],
            'correct': 1,
            'explanation': 'Accounts that don\'t maintain the minimum balance (rent) get deleted by the network.'
          },
        ],
        'passingScore': 70,
        'xpReward': 25,
      },
      {
        'id': 'programs-quiz',
        'lessonId': 'programs-basics',
        'title': 'Programs Basics Quiz',
        'questions': [
          {
            'id': 'q1',
            'question': 'What is the main difference between Solana programs and smart contracts?',
            'options': ['They are the same', 'Programs are stateless', 'Programs are slower', 'Programs cost more'],
            'correct': 1,
            'explanation': 'Solana programs are stateless - all data is stored in accounts, not in the program itself.'
          },
          {
            'id': 'q2',
            'question': 'What language is most commonly used for Solana programs?',
            'options': ['JavaScript', 'Python', 'Rust', 'Go'],
            'correct': 2,
            'explanation': 'Rust is the most popular language for Solana programs, though C and C++ are also supported.'
          },
          {
            'id': 'q3',
            'question': 'Can programs modify accounts they don\'t own?',
            'options': ['Yes, always', 'No, never', 'Only with permission', 'Only system accounts'],
            'correct': 1,
            'explanation': 'Programs can only modify accounts they own. This is a key security feature of Solana.'
          },
        ],
        'passingScore': 70,
        'xpReward': 25,
      },
    ];
  }
}
