class KapwaUser {
  String id;
  String name;
  String initials;
  String email;
  String role;
  String address;
  String? photoUrl;
  String phone;
  String bio;
  bool hasBusiness;
  String businessName;
  String businessServices;
  String businessHours;
  String businessExperience;
  double rating;
  int completedJobs;
  bool isVerified;
  String status;
  bool roleChosen;

  KapwaUser({
    required this.id,
    required this.name,
    required this.initials,
    required this.email,
    required this.role,
    required this.address,
    this.photoUrl,
    this.phone = '',
    this.bio = '',
    this.hasBusiness = false,
    this.businessName = '',
    this.businessServices = '',
    this.businessHours = '',
    this.businessExperience = '',
    this.rating = 5.0,
    this.completedJobs = 0,
    this.isVerified = true,
    this.status = 'Active',
    this.roleChosen = true,
  });
}

class JobApplicant {
  final String workerId;
  final String workerName;
  final String initials;
  final double rating;
  final int completedJobs;

  JobApplicant({
    required this.workerId,
    required this.workerName,
    required this.initials,
    required this.rating,
    required this.completedJobs,
  });
}

class JobPost {
  String id;
  String customerId;
  String posterName;
  String posterInitials;
  double posterRating;
  int posterCompletedJobs;
  String title;
  String category;
  String description;
  String location;
  String distance;
  String schedule;
  String duration;
  double budget;
  String? photoPath;
  String status;
  List<JobApplicant> applicants;
  String? assignedWorkerId;
  String? assignedWorkerName;
  bool customerRated;
  bool workerRated;
  int createdAt;

  JobPost({
    required this.id,
    required this.customerId,
    required this.posterName,
    required this.posterInitials,
    required this.posterRating,
    required this.posterCompletedJobs,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.distance,
    required this.schedule,
    required this.duration,
    required this.budget,
    this.photoPath,
    this.status = 'Open',
    List<JobApplicant>? applicants,
    this.assignedWorkerId,
    this.assignedWorkerName,
    this.customerRated = false,
    this.workerRated = false,
    this.createdAt = 0,
  }) : applicants = applicants ?? [];
}

class ReviewItem {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final String jobTitle;
  final int stars;
  final List<String> tags;
  final String comment;
  final int ts;

  ReviewItem({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.jobTitle,
    required this.stars,
    required this.tags,
    required this.comment,
    required this.ts,
  });
}

class PaymentTx {
  final String id;
  final String jobTitle;
  final double jobFee;
  final double serviceFee;
  final double commission;
  final double taxAmount;
  final double totalPaid;
  final double workerAmount;
  final String method;
  final String transactionRef;
  final String? proofUrl;
  final int createdAt;
  String disputeNote;
  String status; // Held, Released, Disputed, Refunded

  PaymentTx({
    required this.id,
    required this.jobTitle,
    required this.jobFee,
    required this.serviceFee,
    required this.commission,
    this.taxAmount = 0.0,
    this.totalPaid = 0.0,
    required this.workerAmount,
    required this.method,
    this.transactionRef = '',
    this.proofUrl,
    this.createdAt = 0,
    this.disputeNote = '',
    required this.status,
  });
}

class AdminPayout {
  final String id;
  final double amount;
  final String method;
  final String accountNumber;
  final int ts;

  AdminPayout({
    required this.id,
    required this.amount,
    required this.method,
    required this.accountNumber,
    required this.ts,
  });
}
