enum PayoutStatus {
  pending,
  paid,
  rejected,
}

enum PayoutType {
  subscriptionDiscount,
  cashPayout,
}

class ReferralUser {
  final String id;
  final String name;
  final String email;
  final String? userAvatar;
  final DateTime? createdAt;
  final String? subscriptionType;
  final int activeDays;
  final int onTimePayments;
  final bool isSubscribed;
  final String? subscriptionId;
  final String? subscriptionStatus;

  ReferralUser({
    required this.id,
    required this.name,
    required this.email,
    this.userAvatar,
    this.createdAt,
    this.subscriptionType,
    this.activeDays = 0,
    this.onTimePayments = 0,
    this.isSubscribed = false,
    this.subscriptionId,
    this.subscriptionStatus,
  });

  factory ReferralUser.fromMap(Map<String, dynamic> map, String id) {
    return ReferralUser(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      userAvatar: map['userAvatar'],
      createdAt:
          map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      subscriptionType: map['subscriptionType'],
      activeDays: map['activeDays'] ?? 0,
      onTimePayments: map['onTimePayments'] ?? 0,
      isSubscribed: map['isSubscribed'] ?? false,
      subscriptionId: map['subscriptionId'],
      subscriptionStatus: map['subscriptionStatus'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'userAvatar': userAvatar,
      'createdAt': createdAt?.toIso8601String(),
      'subscriptionType': subscriptionType,
      'activeDays': activeDays,
      'onTimePayments': onTimePayments,
      'isSubscribed': isSubscribed,
      'subscriptionId': subscriptionId,
      'subscriptionStatus': subscriptionStatus,
    };
  }
}

class Payout {
  final String? id;
  final String referrer;
  final String referee;
  final String referrerName;
  final String refereeName;
  final int month;
  final int year;
  final double amount;
  final PayoutType type;
  final PayoutStatus status;
  final String? rejectionReason;
  final DateTime? createdAt;
  final String? RefereeEmail;
  Payout({
    this.id,
    required this.referrer,
    required this.referee,
    required this.referrerName,
    required this.refereeName,
    required this.month,
    required this.year,
    required this.amount,
    required this.type,
    required this.status,
    this.rejectionReason,
    this.createdAt,
    this.RefereeEmail,
  });

  factory Payout.fromMap(Map<String, dynamic> map, String id) {
    return Payout(
      id: id,
      referrer: map['referrer'] ?? '',
      referee: map['referee'] ?? '',
      referrerName: map['referrerName'] ?? '',
      refereeName: map['refereeName'] ?? '',
      month: map['month'] ?? 0,
      year: map['year'] ?? 0,
      amount: (map['amount'] ?? 0.0).toDouble(),
      type: PayoutType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type']?.toString(),
        orElse: () => PayoutType.subscriptionDiscount,
      ),
      status: PayoutStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status']?.toString(),
        orElse: () => PayoutStatus.pending,
      ),
      rejectionReason: map['rejectionReason'],
      createdAt:
          map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      RefereeEmail: map['RefereeEmail'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'referrer': referrer,
      'referee': referee,
      'referrerName': referrerName,
      'refereeName': refereeName,
      'month': month,
      'year': year,
      'amount': amount,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'rejectionReason': rejectionReason,
      'createdAt': createdAt?.toIso8601String(),
      'RefereeEmail': RefereeEmail,
    };
  }
}

class EligibilityStatus {
  final bool isPayoutEligible;
  final bool isCurrentMonthPaid;
  final bool canGetCashPayouts;

  EligibilityStatus({
    this.isPayoutEligible = false,
    this.isCurrentMonthPaid = false,
    this.canGetCashPayouts = false,
  });

  EligibilityStatus copyWith({
    bool? isPayoutEligible,
    bool? isCurrentMonthPaid,
    bool? canGetCashPayouts,
  }) {
    return EligibilityStatus(
      isPayoutEligible: isPayoutEligible ?? this.isPayoutEligible,
      isCurrentMonthPaid: isCurrentMonthPaid ?? this.isCurrentMonthPaid,
      canGetCashPayouts: canGetCashPayouts ?? this.canGetCashPayouts,
    );
  }
}
