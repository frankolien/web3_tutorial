# Slean Cloud Functions

This directory contains the Firebase Cloud Functions for the Slean MVP backend.

## Setup

1. **Install Firebase CLI**
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase**
   ```bash
   firebase login
   ```

3. **Initialize Firebase Functions**
   ```bash
   cd functions
   npm install
   ```

4. **Deploy Functions**
   ```bash
   firebase deploy --only functions
   ```

## Required Environment Variables

Set these in Firebase Functions config:

```bash
# Email service (SendGrid)
firebase functions:config:set sendgrid.api_key="YOUR_SENDGRID_API_KEY"
firebase functions:config:set sendgrid.from_email="noreply@slean.app"

# Google OAuth (for X/Twitter integration)
firebase functions:config:set oauth.google.client_id="YOUR_GOOGLE_CLIENT_ID"
firebase functions:config:set oauth.google.client_secret="YOUR_GOOGLE_CLIENT_SECRET"

# X/Twitter OAuth
firebase functions:config:set oauth.twitter.client_id="YOUR_TWITTER_CLIENT_ID"
firebase functions:config:set oauth.twitter.client_secret="YOUR_TWITTER_CLIENT_SECRET"

# IDE Worker Configuration
firebase functions:config:set ide.worker_url="YOUR_WORKER_ENDPOINT"
firebase functions:config:set ide.api_key="YOUR_WORKER_API_KEY"
```

## Functions Overview

### Authentication Functions
- `requestEmailOtp` - Send OTP via email
- `verifyEmailOtp` - Verify OTP and create user session
- `createCustomToken` - Create Firebase custom token

### IDE Functions
- `startIdeJob` - Start code execution job
- `getIdeJobStatus` - Get job status and results
- `cancelIdeJob` - Cancel running job

### Progress Functions
- `submitQuiz` - Submit quiz answers and award XP
- `awardXp` - Award XP for various activities
- `updateStreak` - Update user streak
- `getLeaderboards` - Get leaderboard data

### Admin Functions
- `createCourse` - Create new course (admin only)
- `updateLesson` - Update lesson content (admin only)
- `generateReports` - Generate usage reports (admin only)

## Security Rules

### Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Public read access to courses and lessons
    match /courses/{courseId} {
      allow read: if true;
      allow write: if request.auth != null && isAdmin();
    }
    
    match /lessons/{lessonId} {
      allow read: if true;
      allow write: if request.auth != null && isAdmin();
    }
    
    // IDE jobs - users can only access their own
    match /ideJobs/{jobId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.uid;
    }
    
    // Email OTPs - only system can access
    match /emailOtps/{email} {
      allow read, write: if false; // Only accessible via Cloud Functions
    }
    
    function isAdmin() {
      return request.auth != null && 
        request.auth.token.admin == true;
    }
  }
}
```

### Storage Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // User uploads
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Course assets
    match /courses/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && isAdmin();
    }
    
    // IDE job logs
    match /ide-logs/{jobId}/{allPaths=**} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.metadata.uid;
    }
    
    function isAdmin() {
      return request.auth != null && 
        request.auth.token.admin == true;
    }
  }
}
```

## IDE Worker Integration

The IDE functions integrate with external worker containers that handle Rust/BPF compilation:

1. **Job Queue**: Uses Cloud Tasks or Pub/Sub
2. **Worker Endpoint**: HTTP endpoint that receives jobs
3. **Sandboxing**: Workers run in isolated containers
4. **Resource Limits**: CPU, memory, and time limits enforced

## Monitoring and Logging

- **Cloud Logging**: All function logs are automatically captured
- **Error Reporting**: Errors are tracked in Firebase Console
- **Performance Monitoring**: Function execution times and memory usage
- **Custom Metrics**: XP awards, job completions, user activity

## Cost Optimization

- **Function Timeout**: Set appropriate timeouts (max 9 minutes)
- **Memory Allocation**: Right-size memory for each function
- **Cold Start**: Use connection pooling for external services
- **Caching**: Cache frequently accessed data
- **Batch Operations**: Group multiple operations when possible

## Development

1. **Local Development**
   ```bash
   firebase emulators:start --only functions
   ```

2. **Testing**
   ```bash
   npm test
   ```

3. **Deployment**
   ```bash
   firebase deploy --only functions
   ```

## Next Steps

1. Implement the actual Cloud Functions code
2. Set up IDE worker containers
3. Configure email service (SendGrid)
4. Set up monitoring and alerting
5. Implement rate limiting and security measures
