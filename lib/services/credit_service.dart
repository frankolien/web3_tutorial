import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'preferences_service.dart';

/// Service for managing user credits including free credits
class CreditService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _freeCreditsKey = 'free_credits_claimed';
  static const int _newUserFreeCredits = 5;
  static const int _dailyFreeCredits = 1;
  static const String _lastDailyClaimKey = 'last_daily_claim';

  /// Check if user is eligible for new user free credits
  static Future<bool> isEligibleForNewUserCredits() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final hasClaimed = await PreferencesService.getBool(_freeCreditsKey) ?? false;
    if (hasClaimed) return false;

    // Check if user has any existing credits in Firestore
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        final currentCredits = data['ideCredits'] as int? ?? 0;
        final hasUsedCredits = data['hasUsedCredits'] as bool? ?? false;
        final freeCreditsAwarded = data['freeCreditsAwarded'] as bool? ?? false;
        
        // If user has credits, has used credits, or has been awarded free credits, they're not eligible
        return currentCredits == 0 && !hasUsedCredits && !freeCreditsAwarded;
      }
    } catch (e) {
      // If there's an error, assume they're eligible
      print('Firestore error: $e');
      return true;
    }

    return true;
  }

  /// Check if user is eligible for daily free credits
  static Future<bool> isEligibleForDailyCredits() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final lastClaimString = await PreferencesService.getString(_lastDailyClaimKey);
    
    if (lastClaimString == null) return true;

    try {
      final lastClaim = DateTime.parse(lastClaimString);
      final now = DateTime.now();
      final difference = now.difference(lastClaim);
      
      // Can claim daily credits if more than 24 hours have passed
      return difference.inHours >= 24;
    } catch (e) {
      return true;
    }
  }

  /// Award new user free credits
  static Future<bool> awardNewUserCredits() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final isEligible = await isEligibleForNewUserCredits();
    if (!isEligible) return false;

    try {
      // Update Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'ideCredits': _newUserFreeCredits,
        'hasUsedCredits': false,
        'freeCreditsAwarded': true,
        'lastUpdated': Timestamp.now(),
      }, SetOptions(merge: true));

      // Mark as claimed in local storage
      await PreferencesService.setBool(_freeCreditsKey, true);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Award daily free credits
  static Future<bool> awardDailyCredits() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final isEligible = await isEligibleForDailyCredits();
    if (!isEligible) return false;

    try {
      // Get current credits
      final userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      int currentCredits = 0;
      if (userDoc.exists) {
        currentCredits = userDoc.data()?['ideCredits'] as int? ?? 0;
      }

      // Add daily credits
      final newCredits = currentCredits + _dailyFreeCredits;

      // Update Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'ideCredits': newCredits,
        'lastDailyClaim': Timestamp.now(),
        'lastUpdated': Timestamp.now(),
      }, SetOptions(merge: true));

      // Update local storage
      await PreferencesService.setString(_lastDailyClaimKey, DateTime.now().toIso8601String());

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check if user has claimed any free credits
  static Future<bool> hasClaimedFreeCredits() async {
    return await PreferencesService.getBool(_freeCreditsKey) ?? false;
  }

  /// Get the last daily claim date
  static Future<DateTime?> getLastDailyClaim() async {
    final lastClaimString = await PreferencesService.getString(_lastDailyClaimKey);
    
    if (lastClaimString == null) return null;

    try {
      return DateTime.parse(lastClaimString);
    } catch (e) {
      return null;
    }
  }

  /// Get time until next daily credit is available
  static Future<Duration?> getTimeUntilNextDailyCredit() async {
    final lastClaim = await getLastDailyClaim();
    if (lastClaim == null) return null;

    final now = DateTime.now();
    final nextClaim = lastClaim.add(const Duration(hours: 24));
    
    if (now.isAfter(nextClaim)) return Duration.zero;
    
    return nextClaim.difference(now);
  }

  /// Format time remaining for daily credits
  static String formatTimeRemaining(Duration duration) {
    if (duration == Duration.zero) return 'Available now';
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// Deduct credits when running code
  static Future<bool> deductCredits(int amount) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return false;

      final data = userDoc.data()!;
      final currentCredits = data['ideCredits'] as int? ?? 0;

      if (currentCredits < amount) return false;

      final newCredits = currentCredits - amount;

      await _firestore.collection('users').doc(user.uid).update({
        'ideCredits': newCredits,
        'hasUsedCredits': true,
        'lastUsed': Timestamp.now(),
        'lastUpdated': Timestamp.now(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get user's credit history
  static Future<List<Map<String, dynamic>>> getCreditHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('creditTransactions')
          .where('userId', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Record a credit transaction
  static Future<void> recordTransaction({
    required String type, // 'purchase', 'free', 'usage'
    required int amount,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('creditTransactions').add({
        'userId': user.uid,
        'type': type,
        'amount': amount,
        'description': description,
        'metadata': metadata ?? {},
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      // Don't throw - this is not critical
      print('Failed to record credit transaction: $e');
    }
  }
}
