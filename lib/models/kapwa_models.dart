class KapwaUser {
  String id;
  String name;
  String initials;
  String email;
  String role; // 'customer', 'worker', 'admin'
  String address;
  double rating;
  int completedJobs;
  bool isVerified;
  String status; // 'Active', 'Suspended'

  KapwaUser({
    required this.id,
    required this.name,
    required this.initials,
    required this.email,
    required this.role,
    required this.address,
    this.rating = 4.8,
    this.completedJobs = 0,
    this.isVerified = true,
    this.status = 'Active',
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
  String category; // Cleaning, Repairs, Delivery, Tutoring
  String description;
  String location;
  String distance;
  String schedule;
  String duration;
  double budget;
  String? photoPath;
  String status; // Open, Accepted, In Progress, Awaiting Confirmation, Completed, Removed
  List<String> applicants;
  String? assignedWorkerId;
  String? assignedWorkerName;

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
    List<String>? applicants,
    this.assignedWorkerId,
    this.assignedWorkerName,
  }) : applicants = applicants ?? [];
}

class ChatMessage {
  final String senderName;
  final String text;
  final String time;
  final bool isMe;

  ChatMessage({
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMe,
  });
}

class PaymentTx {
  final String id;
  final String jobTitle;
  final double jobFee;
  final double serviceFee;
  final double commission;
  final double workerAmount;
  final String method;
  String status; // Held, Released

  PaymentTx({
    required this.id,
    required this.jobTitle,
    required this.jobFee,
    required this.serviceFee,
    required this.commission,
    required this.workerAmount,
    required this.method,
    required this.status,
  });
}