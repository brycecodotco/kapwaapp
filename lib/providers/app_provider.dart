import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';

import '../core/error_messages.dart';
import '../models/kapwa_models.dart';
import '../services/cloudinary_service.dart';

class AppProvider extends ChangeNotifier {
  static const double serviceFee = 20.0;
  static const double commissionRate = 0.10;
  // Live configurable Admin rates & escrow accounts (synced with Firebase)
  double liveServiceFee = 20.0;
  double liveCommissionRate = 0.10; // 10%
  double liveTaxRate = 0.12; // 12% PH VAT
  String adminGcash = '0917 123 4567';
  String adminMaya = '0918 765 4321';

  List<AdminPayout> adminPayouts = [];
  StreamSubscription? _settingsSub;
  StreamSubscription? _payoutsSub;
  static const String _dbUrl =
      'https://kapwaflutter-default-rtdb.asia-southeast1.firebasedatabase.app';

  final _auth = FirebaseAuth.instance;
  late final DatabaseReference _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: _dbUrl,
  ).ref();
  final _cloudinary = CloudinaryService();

  KapwaUser? currentUser;
  User? _pendingGoogleUser;
  String searchQuery = '';
  String selectedCategory = 'All';
  String locationFilter = 'All Locations';
  String sortBy = 'Newest';
  bool showSavedOnly = false;
  final Set<String> savedJobIds = {};
  bool simulateOffline = false;

  List<KapwaUser> users = [];
  List<JobPost> jobs = [];
  List<ReviewItem> reviews = [];
  List<PaymentTx> transactions = [];
  List<String> categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];
  StreamSubscription? _categoriesSub;

  StreamSubscription? _jobsSub;
  StreamSubscription? _usersSub;
  StreamSubscription? _reviewsSub;
  StreamSubscription? _txSub;

  KapwaUser _userFromMap(
    String id,
    Map<dynamic, dynamic> m, {
    String fallbackEmail = '',
  }) {
    return KapwaUser(
      id: id,
      name: (m['name'] ?? '').toString(),
      initials: (m['initials'] ?? 'U').toString(),
      email: (m['email'] ?? fallbackEmail).toString(),
      role: (m['role'] ?? 'worker').toString(),
      address: (m['address'] ?? '').toString(),
      photoUrl: m['photoUrl']?.toString(),
      phone: (m['phone'] ?? '').toString(),
      bio: (m['bio'] ?? '').toString(),
      hasBusiness: m['hasBusiness'] == true,
      businessName: (m['businessName'] ?? '').toString(),
      businessServices: (m['businessServices'] ?? '').toString(),
      businessHours: (m['businessHours'] ?? '').toString(),
      businessExperience: (m['businessExperience'] ?? '').toString(),
      rating: (m['rating'] ?? 5.0).toDouble(),
      completedJobs: (m['completedJobs'] ?? 0) is int ? m['completedJobs'] : 0,
      isVerified: m['isVerified'] ?? true,
      status: (m['status'] ?? 'Active').toString(),
      roleChosen: m['roleChosen'] == true,
    );
  }

  List<JobPost> _parseJobs(dynamic raw) {
    if (raw == null || raw is! Map) return [];
    final List<JobPost> parsed = [];
    raw.forEach((key, value) {
      try {
        if (value is! Map) return;
        final m = Map<dynamic, dynamic>.from(value);
        final rawApps = m['applicants'];
        final List<JobApplicant> appList = [];
        if (rawApps is Map) {
          rawApps.forEach((k, v) {
            if (v is Map) {
              appList.add(
                JobApplicant(
                  workerId: k.toString(),
                  workerName: (v['workerName'] ?? 'Worker').toString(),
                  initials: (v['initials'] ?? 'W').toString(),
                  rating: (v['rating'] ?? 5.0).toDouble(),
                  completedJobs: (v['completedJobs'] ?? 0) is int
                      ? v['completedJobs']
                      : 0,
                ),
              );
            }
          });
        }
        parsed.add(
          JobPost(
            id: key.toString(),
            customerId: (m['customer_id'] ?? '').toString(),
            posterName: (m['posterName'] ?? 'Client').toString(),
            posterInitials: (m['posterInitials'] ?? 'C').toString(),
            posterRating: (m['posterRating'] ?? 5.0).toDouble(),
            posterCompletedJobs: (m['posterCompletedJobs'] ?? 0) is int
                ? m['posterCompletedJobs']
                : 0,
            title: (m['title'] ?? '').toString(),
            category: (m['category'] ?? 'Cleaning').toString(),
            description: (m['description'] ?? '').toString(),
            location: (m['location'] ?? '').toString(),
            distance: (m['distance'] ?? '1.2 km').toString(),
            schedule: (m['schedule'] ?? '').toString(),
            duration: (m['duration'] ?? '2 hrs').toString(),
            budget: (m['budget'] ?? 0).toDouble(),
            photoPath: m['photoUrl']?.toString(),
            status: (m['status'] ?? 'Open').toString(),
            applicants: appList,
            assignedWorkerId: m['assignedWorkerId']?.toString(),
            assignedWorkerName: m['assignedWorkerName']?.toString(),
            customerRated: m['customerRated'] == true,
            workerRated: m['workerRated'] == true,
            createdAt: (m['createdAt'] ?? 0) is int ? m['createdAt'] : 0,
          ),
        );
      } catch (e) {
        debugPrint('Job parse skip: $e');
      }
    });
    parsed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return parsed;
  }

  void _startListeners() {
    _jobsSub?.cancel();
    _jobsSub = _db.child('jobs').onValue.listen((event) {
      jobs = _parseJobs(event.snapshot.value);
      notifyListeners();
    });

    _usersSub?.cancel();
    _usersSub = _db.child('users').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is! Map) {
        users = [];
      } else {
        users = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return _userFromMap(e.key.toString(), m);
        }).toList();

        if (currentUser != null) {
          final me = users.where((u) => u.id == currentUser!.id).toList();
          if (me.isNotEmpty) currentUser = me.first;
        }
      }
      notifyListeners();
    });

    _reviewsSub?.cancel();
    _reviewsSub = _db.child('reviews').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is! Map) {
        reviews = [];
      } else {
        final list = <ReviewItem>[];
        data.forEach((k, v) {
          if (v is Map) {
            list.add(
              ReviewItem(
                id: k.toString(),
                fromUserId: (v['fromUserId'] ?? '').toString(),
                fromUserName: (v['fromUserName'] ?? 'Kapwa User').toString(),
                toUserId: (v['toUserId'] ?? '').toString(),
                jobTitle: (v['jobTitle'] ?? 'Small Job').toString(),
                stars: (v['stars'] ?? 5) is int ? v['stars'] : 5,
                tags: v['tags'] is List ? List<String>.from(v['tags']) : [],
                comment: (v['comment'] ?? '').toString(),
                ts: (v['ts'] ?? 0) is int ? v['ts'] : 0,
              ),
            );
          }
        });
        list.sort((a, b) => b.ts.compareTo(a.ts));
        reviews = list;
      }
      notifyListeners();
    });

    _txSub?.cancel();
    _txSub = _db.child('transactions').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is! Map) {
        transactions = [];
      } else {
        transactions = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          final jf = (m['jobFee'] ?? 0).toDouble();
          final sf = (m['serviceFee'] ?? 0).toDouble();
          final tx = (m['taxAmount'] ?? 0).toDouble();
          return PaymentTx(
            id: e.key.toString(),
            jobTitle: (m['jobTitle'] ?? '').toString(),
            jobFee: jf,
            serviceFee: sf,
            commission: (m['commission'] ?? 0).toDouble(),
            taxAmount: tx,
            totalPaid: (m['totalPaid'] ?? (jf + sf + tx)).toDouble(),
            workerAmount: (m['workerAmount'] ?? 0).toDouble(),
            method: (m['method'] ?? 'GCash').toString(),
            transactionRef: (m['transactionRef'] ?? '').toString(),
            proofUrl: m['proofUrl']?.toString(),
            createdAt: (m['createdAt'] ?? 0) is int ? m['createdAt'] : 0,
            disputeNote: (m['disputeNote'] ?? '').toString(),
            status: (m['status'] ?? 'Held').toString(),
          );
        }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      notifyListeners();
    });

    _settingsSub?.cancel();
    _settingsSub = _db.child('admin_settings').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        liveServiceFee = (data['serviceFee'] ?? 20.0).toDouble();
        liveCommissionRate = (data['commissionRate'] ?? 0.10).toDouble();
        liveTaxRate = (data['taxRate'] ?? 0.12).toDouble();
        adminGcash = (data['adminGcash'] ?? '0917 123 4567').toString();
        adminMaya = (data['adminMaya'] ?? '0918 765 4321').toString();
        notifyListeners();
      }
    });

    _payoutsSub?.cancel();
    _payoutsSub = _db.child('admin_payouts').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is! Map) {
        adminPayouts = [];
      } else {
        adminPayouts = data.entries.map((e) {
          final m = Map<dynamic, dynamic>.from(e.value);
          return AdminPayout(
            id: e.key.toString(),
            amount: (m['amount'] ?? 0).toDouble(),
            method: (m['method'] ?? 'GCash').toString(),
            accountNumber: (m['accountNumber'] ?? '').toString(),
            ts: (m['ts'] ?? 0) is int ? m['ts'] : 0,
          );
        }).toList()..sort((a, b) => b.ts.compareTo(a.ts));
      }
      notifyListeners();
    });

    _categoriesSub?.cancel();
    _categoriesSub = _db.child('categories').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map && data.isNotEmpty) {
        categories = data.values.map((e) => e.toString()).toList();
      } else {
        categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];
      }
      notifyListeners();
    });
  }

  Future<void> refreshJobs() async {
    final snap = await _db.child('jobs').get();
    jobs = _parseJobs(snap.value);
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Please enter both your email and password.';
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _loadUserProfile(cred.user!.uid, email.trim());
    } on FirebaseAuthException catch (e) {
      return FriendlyErrors.fromAuth(e);
    } catch (e) {
      return FriendlyErrors.fromException(
        e,
        fallback: 'Unable to log in right now. Please try again.',
      );
    }
  }

  Future<String?> _loadUserProfile(String uid, String fallbackEmail) async {
    final snap = await _db.child('users/$uid').get();
    if (!snap.exists) {
      return 'We could not find your account details. Please create an account first.';
    }
    final m = Map<dynamic, dynamic>.from(snap.value as Map);
    if (m['status'] == 'Suspended') {
      await _auth.signOut();
      return 'Your account is currently suspended. Please contact support for help.';
    }
    currentUser = _userFromMap(uid, m, fallbackEmail: fallbackEmail);
    _startListeners();
    await refreshJobs();
    notifyListeners();
    return null;
  }

  Future<String?> signInWithGoogle() async {
    try {
      UserCredential cred;
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        cred = await _auth.signInWithPopup(googleProvider);
      } else {
        final googleSignIn = GoogleSignIn();
        try {
          await googleSignIn.signOut();
        } catch (_) {}
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) return 'CANCELED';
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        cred = await _auth.signInWithCredential(credential);
      }

      final user = cred.user;
      if (user == null)
        return 'Could not sign in with Google. Please try again.';

      final snap = await _db.child('users/${user.uid}').get();
      if (!snap.exists) {
        _pendingGoogleUser = user;
        return 'NEW_GOOGLE_USER';
      }
      final m = Map<dynamic, dynamic>.from(snap.value as Map);
      if (m['roleChosen'] != true && m['role'] != 'admin') {
        _pendingGoogleUser = user;
        return 'NEW_GOOGLE_USER';
      }
      return await _loadUserProfile(user.uid, user.email ?? '');
    } on FirebaseAuthException catch (e) {
      return FriendlyErrors.fromAuth(e);
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      return FriendlyErrors.fromException(
        e,
        fallback: 'Could not sign in with Google right now. Please try again.',
      );
    }
  }

  Future<void> completeGoogleRegistration(String role) async {
    final user = _pendingGoogleUser;
    if (user == null) return;
    final name = user.displayName ?? 'Kapwa User';
    final initials = _makeInitials(name);

    final ref = _db.child('users/${user.uid}');
    final snap = await ref.get();
    if (snap.exists) {
      await ref.update({'role': role, 'roleChosen': true});
    } else {
      await ref.set({
        'name': name,
        'initials': initials,
        'email': user.email ?? '',
        'role': role,
        'roleChosen': true,
        'address': 'Davao City',
        'rating': 5.0,
        'completedJobs': 0,
        'isVerified': true,
        'status': 'Active',
      });
    }

    _pendingGoogleUser = null;
    await _loadUserProfile(user.uid, user.email ?? '');
  }

  String _makeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'K';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<String?> updateProfile({
    required String name,
    required String address,
    required String phone,
    required String bio,
    bool hasBusiness = false,
    String businessName = '',
    String businessServices = '',
    String businessHours = '',
    String businessExperience = '',
    XFile? newPhoto,
  }) async {
    final u = currentUser;
    if (u == null) return 'Please log in again to save your changes.';

    try {
      String? photoUrl = u.photoUrl;
      if (newPhoto != null) {
        final uploaded = await _cloudinary.uploadXFile(newPhoto);
        if (uploaded == null) {
          return 'We could not upload your photo right now. Please try another image or try again later.';
        }
        photoUrl = uploaded;
      }

      final initials = _makeInitials(name);
      await _db.child('users/${u.id}').update({
        'name': name.trim(),
        'initials': initials,
        'address': address.trim(),
        'phone': phone.trim(),
        'bio': bio.trim(),
        'photoUrl': photoUrl ?? '',
        'hasBusiness': hasBusiness,
        'businessName': hasBusiness ? businessName.trim() : '',
        'businessServices': hasBusiness ? businessServices.trim() : '',
        'businessHours': hasBusiness ? businessHours.trim() : '',
        'businessExperience': hasBusiness ? businessExperience.trim() : '',
      });

      u.name = name.trim();
      u.initials = initials;
      u.address = address.trim();
      u.phone = phone.trim();
      u.bio = bio.trim();
      u.photoUrl = photoUrl;
      u.hasBusiness = hasBusiness;
      u.businessName = hasBusiness ? businessName.trim() : '';
      u.businessServices = hasBusiness ? businessServices.trim() : '';
      u.businessHours = hasBusiness ? businessHours.trim() : '';
      u.businessExperience = hasBusiness ? businessExperience.trim() : '';
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Profile update error: $e');
      return FriendlyErrors.fromException(
        e,
        fallback: 'We could not save your profile changes right now. Please try again.',
      );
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
      final initials = _makeInitials(name);

      await _db.child('users/$uid').set({
        'name': name.trim(),
        'initials': initials,
        'email': email.trim(),
        'role': role,
        'roleChosen': true,
        'address': address,
        'rating': 5.0,
        'completedJobs': 0,
        'isVerified': true,
        'status': 'Active',
      });

      return await _loadUserProfile(uid, email.trim());
    } on FirebaseAuthException catch (e) {
      return FriendlyErrors.fromAuth(e);
    } catch (e) {
      return FriendlyErrors.fromException(
        e,
        fallback: 'Could not create your account right now. Please try again.',
      );
    }
  }

  Future<String?> resetPassword(String email) async {
    if (email.trim().isEmpty) return 'Please enter your email address first.';
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return FriendlyErrors.fromAuth(e);
    } catch (e) {
      return FriendlyErrors.fromException(
        e,
        fallback: 'Unable to send the reset email right now.',
      );
    }
  }

  Future<void> logout() async {
    await _jobsSub?.cancel();
    await _usersSub?.cancel();
    await _reviewsSub?.cancel();
    await _txSub?.cancel();
    await _categoriesSub?.cancel();
    await _settingsSub?.cancel();
    await _payoutsSub?.cancel();
    try {
      if (!kIsWeb) await GoogleSignIn().signOut();
    } catch (_) {}
    await _auth.signOut();
    currentUser = null;
    notifyListeners();
  }

  List<String> get availableLocations {
    final set = <String>{'All Locations'};
    if ((currentUser?.address ?? '').isNotEmpty) {
      set.add('Near Me (${currentUser!.address.split(',').last.trim()})');
    }
    for (final j in jobs) {
      if (j.status == 'Open' && j.location.trim().isNotEmpty) {
        set.add(j.location.trim());
      }
    }
    return set.toList();
  }

  List<JobPost> get workerOpenJobs {
    final list = jobs.where((job) {
      if (job.status != 'Open') return false;
      if (showSavedOnly && !savedJobIds.contains(job.id)) return false;
      final matchesCat =
          selectedCategory == 'All' || job.category == selectedCategory;
      final q = searchQuery.toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          job.title.toLowerCase().contains(q) ||
          job.description.toLowerCase().contains(q) ||
          job.location.toLowerCase().contains(q) ||
          job.category.toLowerCase().contains(q);

      bool matchesLoc = true;
      if (locationFilter.startsWith('Near Me (')) {
        final city = (currentUser?.address ?? '')
            .split(',')
            .last
            .trim()
            .toLowerCase();
        matchesLoc = city.isEmpty || job.location.toLowerCase().contains(city);
      } else if (locationFilter != 'All Locations') {
        matchesLoc = job.location.toLowerCase().contains(
          locationFilter.toLowerCase(),
        );
      }
      return matchesCat && matchesQuery && matchesLoc;
    }).toList();

    if (sortBy == 'Highest Pay') {
      list.sort((a, b) => b.budget.compareTo(a.budget));
    } else if (sortBy == 'Lowest Pay') {
      list.sort((a, b) => a.budget.compareTo(b.budget));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  List<JobPost> get workerMyJobs {
    final uid = currentUser?.id ?? _auth.currentUser?.uid ?? '';
    return jobs.where((job) {
      if (job.status == 'Removed') return false;
      return job.assignedWorkerId == uid ||
          job.applicants.any((a) => a.workerId == uid);
    }).toList();
  }

  List<JobPost> get clientMyJobs {
    final uid = currentUser?.id ?? _auth.currentUser?.uid ?? '';
    return jobs
        .where((job) => job.customerId == uid && job.status != 'Removed')
        .toList();
  }

  List<JobPost> get chatJobs {
    final uid = currentUser?.id ?? _auth.currentUser?.uid ?? '';
    return jobs.where((job) {
      if (job.status == 'Open' || job.status == 'Removed') return false;
      if (job.assignedWorkerId == null || job.assignedWorkerId!.isEmpty)
        return false;
      if (currentUser?.role == 'customer') {
        return job.customerId == uid;
      }
      return job.assignedWorkerId == uid;
    }).toList();
  }

  KapwaUser? findUserById(String uid) {
    final matches = users.where((u) => u.id == uid).toList();
    return matches.isNotEmpty ? matches.first : null;
  }

  List<ReviewItem> reviewsForUser(String uid) =>
      reviews.where((r) => r.toUserId == uid).toList();

  List<JobPost> jobHistoryForWorker(String uid) => jobs
      .where((j) => j.assignedWorkerId == uid && j.status != 'Removed')
      .toList();

  double workerTotalEarnings(String uid) {
    return jobHistoryForWorker(uid)
        .where((j) => j.status == 'Completed')
        .fold(0.0, (sum, j) => sum + (j.budget * (1 - commissionRate)));
  }

  Map<String, int> usualJobCategoriesForClient(String clientId) {
    final counts = <String, int>{};
    for (final j in jobs) {
      if (j.customerId == clientId && j.status != 'Removed') {
        counts[j.category] = (counts[j.category] ?? 0) + 1;
      }
    }
    return counts;
  }

  void setCategory(String category) {
    selectedCategory = selectedCategory == category ? 'All' : category;
    notifyListeners();
  }

  void setLocationFilter(String loc) {
    locationFilter = loc;
    notifyListeners();
  }

  void setSortBy(String sort) {
    sortBy = sort;
    notifyListeners();
  }

  void toggleShowSavedOnly() {
    showSavedOnly = !showSavedOnly;
    notifyListeners();
  }

  void setSearch(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void toggleSaveJob(String jobId) {
    savedJobIds.contains(jobId)
        ? savedJobIds.remove(jobId)
        : savedJobIds.add(jobId);
    notifyListeners();
  }

  Future<String?> addJob({
    required String title,
    required String category,
    required String description,
    required String location,
    required String schedule,
    required double budget,
    String? photoPath,
  }) async {
    try {
      String? uploadedUrl;
      if (photoPath != null && photoPath.isNotEmpty) {
        try {
          uploadedUrl = await _cloudinary.uploadPhoto(File(photoPath));
        } catch (e) {
          debugPrint('Cloudinary skipped/failed: $e');
        }
      }

      final uid = currentUser?.id ?? _auth.currentUser?.uid ?? '';
      final now = DateTime.now().millisecondsSinceEpoch;
      final newRef = _db.child('jobs').push();
      await newRef.set({
        'customer_id': uid,
        'posterName': currentUser?.name ?? 'Client',
        'posterInitials': currentUser?.initials ?? 'C',
        'posterRating': currentUser?.rating ?? 5.0,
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
        'createdAt': now,
      });

      await refreshJobs();
      return null;
    } catch (e) {
      debugPrint('Add job error: $e');
      return FriendlyErrors.fromException(
        e,
        fallback: 'We could not post your job right now. Please try again.',
      );
    }
  }

  Future<void> applyToJob(JobPost job) async {
    final u = currentUser;
    if (u == null) return;
    await _db.child('jobs/${job.id}/applicants/${u.id}').set({
      'workerName': u.name,
      'initials': u.initials,
      'rating': u.rating,
      'completedJobs': u.completedJobs,
    });
    await refreshJobs();
  }

  Future<void> bookWorker(JobPost job, JobApplicant applicant) async {
    await _db.child('jobs/${job.id}').update({
      'status': 'Accepted',
      'assignedWorkerId': applicant.workerId,
      'assignedWorkerName': applicant.workerName,
    });
    await refreshJobs();
  }

  Stream<DatabaseEvent> jobChatStream(String jobId) {
    return _db.child('chats/$jobId').orderByChild('ts').onValue;
  }

  Future<bool> sendJobMessage(String jobId, String text) async {
    if (simulateOffline) return false;
    try {
      final now = TimeOfDay.now();
      final timeStr =
          '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';
      await _db.child('chats/$jobId').push().set({
        'senderId': currentUser?.id ?? '',
        'senderName': currentUser?.name ?? 'User',
        'text': text,
        'time': timeStr,
        'ts': ServerValue.timestamp,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> holdPayment(
    JobPost job,
    String method, {
    required String transactionRef,
    XFile? proofImage,
  }) async {
    if (simulateOffline) {
      return 'No internet connection. Please check your Wi-Fi or mobile data.';
    }
    try {
      final txRef = _db.child('transactions/${job.id}');
      final snap = await txRef.get();
      if (snap.exists) {
        return 'Payment has already been submitted for this job.';
      }

      String? proofUrl;
      if (proofImage != null) {
        proofUrl = await _cloudinary.uploadXFile(proofImage);
        if (proofUrl == null) {
          return 'Could not upload your payment screenshot right now. Please try again.';
        }
      }

      final commission = job.budget * liveCommissionRate;
      final taxAmount = job.budget * liveTaxRate;
      final totalPaid = job.budget + liveServiceFee + taxAmount;

      await txRef.set({
        'jobTitle': job.title,
        'jobFee': job.budget,
        'serviceFee': liveServiceFee,
        'commission': commission,
        'taxAmount': taxAmount,
        'totalPaid': totalPaid,
        'workerAmount': job.budget - commission,
        'method': method,
        'transactionRef': transactionRef.trim(),
        'proofUrl': proofUrl ?? '',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'status': 'Held',
      });
      await _db.child('jobs/${job.id}').update({'status': 'In Progress'});
      await refreshJobs();
      return null;
    } catch (e) {
      return FriendlyErrors.fromException(
        e,
        fallback: 'Could not process your payment right now. Please try again.',
      );
    }
  }

  Future<void> markJobDone(JobPost job) async {
    await _db.child('jobs/${job.id}').update({
      'status': 'Awaiting Confirmation',
    });
    await refreshJobs();
  }

  Future<void> confirmCompletion(JobPost job) async {
    await _db.child('jobs/${job.id}').update({'status': 'Completed'});
    await _db.child('transactions/${job.id}').update({'status': 'Released'});
    await refreshJobs();
  }

  Future<void> submitReview({
    required JobPost job,
    required int stars,
    required List<String> tags,
    required String comment,
  }) async {
    final isCustomer = currentUser?.role == 'customer';
    final targetUserId = isCustomer ? job.assignedWorkerId : job.customerId;
    if (targetUserId == null || targetUserId.isEmpty) return;

    await _db.child('reviews/${job.id}_${currentUser!.id}').set({
      'fromUserId': currentUser!.id,
      'fromUserName': currentUser!.name,
      'toUserId': targetUserId,
      'jobTitle': job.title,
      'stars': stars,
      'tags': tags,
      'comment': comment,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });

    await _db.child('jobs/${job.id}').update({
      isCustomer ? 'customerRated' : 'workerRated': true,
    });

    final userSnap = await _db.child('users/$targetUserId').get();
    if (userSnap.exists) {
      final m = Map<dynamic, dynamic>.from(userSnap.value as Map);
      final oldRating = (m['rating'] ?? 5.0).toDouble();
      final count = (m['completedJobs'] ?? 0) is int
          ? m['completedJobs'] as int
          : 0;
      final newCount = count + 1;
      final newRating = ((oldRating * count) + stars) / newCount;
      await _db.child('users/$targetUserId').update({
        'rating': double.parse(newRating.toStringAsFixed(1)),
        'completedJobs': newCount,
      });
    }
    await refreshJobs();
  }

  Future<void> toggleSuspendUser(KapwaUser user) async {
    final nextStatus = user.status == 'Active' ? 'Suspended' : 'Active';
    await _db.child('users/${user.id}').update({'status': nextStatus});
  }

  Future<void> toggleVerifyUser(KapwaUser user) async {
    await _db.child('users/${user.id}').update({
      'isVerified': !user.isVerified,
    });
  }

  Future<void> removeJob(
    JobPost job, {
    String reason = 'Removed by admin for policy violation.',
  }) async {
    await _db.child('jobs/${job.id}').update({'status': 'Removed'});
    // Notify the job poster (BB-ADMIN003)
    if (job.customerId.isNotEmpty) {
      await _db.child('notifications/${job.customerId}').push().set({
        'title': 'Job Post Removed',
        'message': 'Your job "${job.title}" was removed. Reason: $reason',
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
    }
    await refreshJobs();
  }

  Future<void> addCategory(String name) async {
    final clean = name.trim();
    if (clean.isEmpty ||
        categories.any((c) => c.toLowerCase() == clean.toLowerCase()))
      return;
    final updated = [...categories, clean];
    final map = {for (int i = 0; i < updated.length; i++) 'cat_$i': updated[i]};
    await _db.child('categories').set(map);
  }

  Future<void> deleteCategory(String name) async {
    final updated = categories.where((c) => c != name).toList();
    if (updated.isEmpty) return;
    final map = {for (int i = 0; i < updated.length; i++) 'cat_$i': updated[i]};
    await _db.child('categories').set(map);
  }

  Future<void> updateTransactionStatus(
    PaymentTx tx,
    String newStatus, {
    String disputeNote = '',
  }) async {
    await _db.child('transactions/${tx.id}').update({
      'status': newStatus,
      'disputeNote': disputeNote,
    });
    if (newStatus == 'Released') {
      await _db.child('jobs/${tx.id}').update({'status': 'Completed'});
    }
  }

  Future<void> updateAdminSettings({
    required double serviceFeeAmount,
    required double commissionPercent,
    required double taxPercent,
    required String gcash,
    required String maya,
  }) async {
    await _db.child('admin_settings').set({
      'serviceFee': serviceFeeAmount,
      'commissionRate': commissionPercent / 100.0,
      'taxRate': taxPercent / 100.0,
      'adminGcash': gcash.trim(),
      'adminMaya': maya.trim(),
    });
  }

  Future<String?> withdrawAdminEarnings({
    required double amount,
    required String method,
    required String accountNumber,
  }) async {
    if (amount <= 0) return 'Enter a valid amount.';
    if (amount > availableAdminBalance) {
      return 'Amount exceeds your available balance (₱${availableAdminBalance.toStringAsFixed(2)}).';
    }
    await _db.child('admin_payouts').push().set({
      'amount': amount,
      'method': method,
      'accountNumber': accountNumber.trim(),
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
    return null;
  }

  // Revenue & Tax Calculations
  double get totalServiceFees => transactions
      .where((t) => t.status != 'Refunded')
      .fold(0.0, (s, t) => s + t.serviceFee);
  double get totalCommissions => transactions
      .where((t) => t.status != 'Refunded')
      .fold(0.0, (s, t) => s + t.commission);
  double get totalTaxCollected => transactions
      .where((t) => t.status != 'Refunded')
      .fold(0.0, (s, t) => s + t.taxAmount);
  double get totalPlatformIncome => totalServiceFees + totalCommissions;

  double get heldEscrowTotal => transactions
      .where((t) => t.status == 'Held' || t.status == 'Disputed')
      .fold(0.0, (s, t) => s + t.totalPaid);

  double get releasedAdminNetEarnings => transactions
      .where((t) => t.status == 'Released')
      .fold(0.0, (s, t) => s + t.serviceFee + t.commission);

  double get releasedTaxReserve => transactions
      .where((t) => t.status == 'Released')
      .fold(0.0, (s, t) => s + t.taxAmount);

  double get totalWithdrawn => adminPayouts.fold(0.0, (s, p) => s + p.amount);

  double get availableAdminBalance =>
      (releasedAdminNetEarnings - totalWithdrawn).clamp(0.0, double.infinity);
}
