import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Auth getters
  static FirebaseAuth get auth => _auth;
  static FirebaseFirestore get firestore => _firestore;
  static FirebaseStorage get storage => _storage;

  // User management
  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Firestore collections
  static CollectionReference get users => _firestore.collection('users');
  static CollectionReference get courses => _firestore.collection('courses');
  static CollectionReference get lessons => _firestore.collection('lessons');
  static CollectionReference get userProgress => _firestore.collection('user_progress');
  static CollectionReference get challenges => _firestore.collection('challenges');

  // Storage references
  static Reference get storageRef => _storage.ref();
  static Reference get profileImagesRef => _storage.ref('profile_images');
  static Reference get courseImagesRef => _storage.ref('course_images');
}
