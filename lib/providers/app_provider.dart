import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/kapwa_models.dart';
import '../services/cloudinary_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AppProvider extends ChangeNotifier {
  static const double serviceFee = 20.0;
  static const double commissionRate = 0.10;

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseDatabase.instance.ref();
  final _cloudinary = CloudinaryService();

  KapwaUser? currentUser;
  String searchQuery = '';
  String selectedCategory = 'All';
  final Set<String> savedJobIds = {};
  bool simulateOffline = false;

  List<KapwaUser> users = [];
  List<JobPost> jobs = [];
  List<ChatMessage> messages = [];
  List<PaymentTx> transactions = [];

  StreamSubscription? _jobsSub;
  StreamSubscription? _usersSub;
  StreamSubscription? _chatSub;
  StreamSubscription? _txSub;

  void _startListeners() {
    _jobsSub?.cancel();
    _jobsSub = _db.child('jobs').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        jobs = [];
      } else {
        jobs = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return JobPost(
            id: e.key,
            customerId: m['customer_id'] ?? '',
            posterName: m['posterName'] ?? 'User',
            posterInitials: m['posterInitials'] ?? 'U',
            posterRating: (m['posterRating'] ?? 4.8).toDouble(),
            posterCompletedJobs: m['posterCompletedJobs'] ?? 0,
            title: m['title'] ?? '',
            category: m['category'] ?? 'Cleaning',
            description: m['description'] ?? '',
            location: m['location'] ?? '',
            distance: m['distance'] ?? '1.0 km',
            schedule: m['schedule'] ?? '',
            duration: m['duration'] ?? '2 hrs',
            budget: (m['budget'] ?? 0).toDouble(),
            photoPath: m['photoUrl'],
            status: m['status'] ?? 'Open',
            applicants: m['applicants'] != null ? List<String>.from(m['applicants']) : [],
            assignedWorkerId: m['assignedWorkerId'],
            assignedWorkerName: m['assignedWorkerName'],
          );
        }).toList().reversed.toList();
      }
      notifyListeners();
    });

    _usersSub?.cancel();
    _usersSub = _db.child('users').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        users = [];
      } else {
        users = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return KapwaUser(
            id: e.key,
            name: m['name'] ?? '',
            initials: m['initials'] ?? 'U',
            email: m['email'] ?? '',
            role: m['role'] ?? 'worker',
            address: m['address'] ?? '',
            rating: (m['rating'] ?? 4.8).toDouble(),
            completedJobs: m['completedJobs'] ?? 0,
            isVerified: m['isVerified'] ?? true,
            status: m['status'] ?? 'Active',
          );
        }).toList();
      }
      notifyListeners();
    });

    _chatSub?.cancel();
    _chatSub = _db.child('chats/general').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        messages = [];
      } else {
        final entries = data.entries.toList()
          ..sort((a, b) => (a.value['ts'] ?? 0).compareTo(b.value['ts'] ?? 0));
        messages = entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return ChatMessage(
            senderName: m['senderName'] ?? '',
            text: m['text'] ?? '',
            time: m['time'] ?? '',
            isMe: m['senderId'] == currentUser?.id,
          );
        }).toList();
      }
      notifyListeners();
    });

    _txSub?.cancel();
    _txSub = _db.child('transactions').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        transactions = [];
      } else {
        transactions = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return PaymentTx(
            id: e.key,
            jobTitle: m['jobTitle'] ?? '',
            jobFee: (m['jobFee'] ?? 0).toDouble(),
            serviceFee: (m['serviceFee'] ?? 0).toDouble(),
            commission: (m['commission'] ?? 0).toDouble(),
            workerAmount: (m['workerAmount'] ?? 0).toDouble(),
            method: m['method'] ?? 'GCash',
            status: m['status'] ?? 'Held',
          );
        }).toList();
      }
      notifyListeners();
    });
  }

  Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final snap = await _db.child('users/$uid').get();
      if (!snap.exists) return 'User profile not found in database.';

      final m = Map<dynamic, dynamic>.from(snap.value as Map);
      if (m['status'] == 'Suspended') {
        await _auth.signOut();
        return 'Your account has been suspended.'; // WB-ADMIN001
      }

      currentUser = KapwaUser(
        id: uid,
        name: m['name'] ?? '',
        initials: m['initials'] ?? 'U',
        email: m['email'] ?? email,
        role: m['role'] ?? 'worker',
        address: m['address'] ?? '',
        rating: (m['rating'] ?? 4.8).toDouble(),
        completedJobs: m['completedJobs'] ?? 0,
        status: m['status'] ?? 'Active',
      );
      _startListeners();
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login failed.';
    }
  }

  Future<String?> signInWithGoogle() async {
  try {
    UserCredential cred;
    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return 'Google sign-in canceled.';
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      cred = await _auth.signInWithCredential(credential);
    }

    final user = cred.user;
    if (user == null) return 'Google sign-in failed.';
    final uid = user.uid;

    final snap = await _db.child('users/$uid').get();
    if (!snap.exists) {
      final name = user.displayName ?? 'Kapwa User';
      final initials = name.isNotEmpty ? name[0].toUpperCase() : 'K';
      await _db.child('users/$uid').set({
        'name': name,
        'initials': initials,
        'email': user.email ?? '',
        'role': 'worker',
        'address': 'Davao City',
        'rating': 5.0,
        'completedJobs': 0,
        'isVerified': true,
        'status': 'Active',
      });
      currentUser = KapwaUser(
        id: uid,
        name: name,
        initials: initials,
        email: user.email ?? '',
        role: 'worker',
        address: 'Davao City',
      );
    } else {
      final m = Map<dynamic, dynamic>.from(snap.value as Map);
      if (m['status'] == 'Suspended') {
        await _auth.signOut();
        return 'Your account has been suspended.';
      }
      currentUser = KapwaUser(
        id: uid,
        name: m['name'] ?? '',
        initials: m['initials'] ?? 'U',
        email: m['email'] ?? '',
        role: m['role'] ?? 'worker',
        address: m['address'] ?? '',
        rating: (m['rating'] ?? 4.8).toDouble(),
        completedJobs: m['completedJobs'] ?? 0,
        status: m['status'] ?? 'Active',
      );
    }

    _startListeners();
    notifyListeners();
    return null;
  } catch (e) {
    return 'Google sign-in error: $e';
  }
}

  Future<String?> register(
    String name,
    String email,
    String password,
    String role,
    String address,
  ) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final initials = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

      await _db.child('users/$uid').set({
        'name': name.trim(),
        'initials': initials,
        'email': email.trim(),
        'role': role,
        'address': address,
        'rating': 5.0,
        'completedJobs': 0,
        'isVerified': true,
        'status': 'Active',
      });

      currentUser = KapwaUser(
        id: uid,
        name: name.trim(),
        initials: initials,
        email: email.trim(),
        role: role,
        address: address,
      );
      _startListeners();
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Registration failed.';
    }
  }

  Future<void> logout() async {
    await _jobsSub?.cancel();
    await _usersSub?.cancel();
    await _chatSub?.cancel();
    await _txSub?.cancel();
    await _auth.signOut();
    currentUser = null;
    notifyListeners();
  }

  List<JobPost> get filteredJobs {
    return jobs.where((job) {
      if (job.status == 'Removed') return false;
      final matchesCat = selectedCategory == 'All' || job.category == selectedCategory;
      final matchesQuery = job.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          job.location.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCat && matchesQuery;
    }).toList();
  }

  void setCategory(String category) {
    selectedCategory = selectedCategory == category ? 'All' : category;
    notifyListeners();
  }

  void setSearch(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setOfflineMode(bool value) {
    simulateOffline = value;
    notifyListeners();
  }

  void toggleSaveJob(String jobId) {
    savedJobIds.contains(jobId) ? savedJobIds.remove(jobId) : savedJobIds.add(jobId);
    notifyListeners();
  }

  Future<void> addJob({
    required String title,
    required String category,
    required String description,
    required String location,
    required String schedule,
    required double budget,
    String? photoPath,
  }) async {
    String? uploadedUrl;
    if (photoPath != null && photoPath.isNotEmpty) {
      uploadedUrl = await _cloudinary.uploadPhoto(File(photoPath));
    }

    await _db.child('jobs').push().set({
      'customer_id': currentUser?.id ?? '',
      'posterName': currentUser?.name ?? 'User',
      'posterInitials': currentUser?.initials ?? 'U',
      'posterRating': currentUser?.rating ?? 4.8,
      'posterCompletedJobs': currentUser?.completedJobs ?? 0,
      'title': title,
      'category': category,
      'description': description,
      'location': location,
      'distance': '1.0 km',
      'schedule': schedule,
      'duration': '2 hrs',
      'budget': budget,
      'photoUrl': uploadedUrl ?? '',
      'status': 'Open',
      'createdAt': ServerValue.timestamp,
    });
  }

  void applyToJob(JobPost job) {
    final initials = currentUser?.initials ?? 'W';
    if (!job.applicants.contains(initials)) {
      final updated = [...job.applicants, initials];
      _db.child('jobs/${job.id}/applicants').set(updated);
    }
  }

  void bookWorker(JobPost job, String workerName) {
    _db.child('jobs/${job.id}').update({
      'status': 'Accepted',
      'assignedWorkerId': 'worker',
      'assignedWorkerName': workerName,
    });
  }

  bool sendMessage(String text) {
    if (simulateOffline) return false;
    _db.child('chats/general').push().set({
      'senderId': currentUser?.id ?? '',
      'senderName': currentUser?.name ?? 'User',
      'text': text,
      'time': 'Now',
      'ts': ServerValue.timestamp,
    });
    return true;
  }

  Future<bool> holdPayment(JobPost job, String method) async {
    if (simulateOffline) return false;
    final txRef = _db.child('transactions/${job.id}');
    final snap = await txRef.get();
    if (snap.exists) return false; // Prevents duplicate payment (NF-005)

    final commission = job.budget * commissionRate;
    await txRef.set({
      'jobTitle': job.title,
      'jobFee': job.budget,
      'serviceFee': serviceFee,
      'commission': commission,
      'workerAmount': job.budget - commission,
      'method': method,
      'status': 'Held',
    });
    await _db.child('jobs/${job.id}').update({'status': 'In Progress'});
    return true;
  }

  void markJobDone(JobPost job) {
    _db.child('jobs/${job.id}').update({'status': 'Awaiting Confirmation'});
  }

  void confirmCompletion(JobPost job) {
    _db.child('jobs/${job.id}').update({'status': 'Completed'});
    _db.child('transactions/${job.id}').update({'status': 'Released'});
  }

  void toggleSuspendUser(KapwaUser user) {
    final nextStatus = user.status == 'Active' ? 'Suspended' : 'Active';
    _db.child('users/${user.id}').update({'status': nextStatus});
  }

  void removeJob(JobPost job) {
    _db.child('jobs/${job.id}').update({'status': 'Removed'});
  }

  double get totalPlatformIncome =>
      transactions.fold(0.0, (sum, t) => sum + t.serviceFee + t.commission);
}