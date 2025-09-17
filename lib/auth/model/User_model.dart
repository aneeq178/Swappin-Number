class UserModel {
  final String id;
  final String name;
  final String email;
  final String password; // Retained as per your request
  String userAvatar;
  List<String> following;
  final List<String> followers;
  String phoneNumber;
  String address;
  String dateOfBirth;
  String gender;
  String phoneCode;
  String SSN;
  bool isSubscribed;
  bool isSubscribedWithCourses;
  String subscriptionId;
  String
      subscriptionType; // New field for subscription type (e.g., "months", "annual", etc.)
  List<String> booksPurchased;
  List<String> blockedUsers; // List of user IDs that this user has blocked
  String
      contentFilterLevel; // "low", "medium", "high" - determines the level of content filtering
  Map<String, dynamic> membershipAgreement; // Store membership agreement data
  String?
      agreementPdfUrl; // URL to the signed agreement PDF in Firebase Storage
  bool isActive; // Track if user is currently active
  DateTime? lastActiveAt; // Track when user was last active
  String? referredBy; // ID of the user who referred this user
  bool? hasFreeTrial;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password, // Retained as per your request
    this.userAvatar = 'https://via.placeholder.com/150',
    List<String>? following,
    this.followers = const [],
    this.phoneNumber = '',
    this.address = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.phoneCode = '',
    this.SSN = '',
    this.isSubscribed = false,
    this.isSubscribedWithCourses = false,
    this.subscriptionId = '',
    this.subscriptionType = '', // Default empty string
    List<String>? booksPurchased,
    List<String>? blockedUsers,
    this.contentFilterLevel = 'medium',
    Map<String, dynamic>? membershipAgreement,
    this.agreementPdfUrl,
    this.isActive = false,
    this.lastActiveAt,
    this.referredBy,
    this.hasFreeTrial = false,
  })  : following = following ?? [],
        booksPurchased = booksPurchased ?? [],
        blockedUsers = blockedUsers ?? [],
        membershipAgreement = membershipAgreement ?? {};

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password, // Retained as per your request
      'userAvatar': userAvatar,
      'following': following,
      'followers': followers,
      'phoneNumber': phoneNumber,
      'address': address,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'phoneCode': phoneCode,
      'SSN': SSN,
      'isSubscribed': isSubscribed,
      'booksPurchased': booksPurchased,
      'isSubscribedWithCourses': isSubscribedWithCourses,
      "subscriptionId": subscriptionId,
      'subscriptionType': subscriptionType, // Added subscriptionType field
      'blockedUsers': blockedUsers,
      'contentFilterLevel': contentFilterLevel,
      'membershipAgreement': membershipAgreement,
      'agreementPdfUrl': agreementPdfUrl,
      'isActive': isActive,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
      'referredBy': referredBy,
      'hasFreeTrial': hasFreeTrial,
    };
  }

  // Create UserModel from Firestore data
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '', // Retained as per your request
      userAvatar: map['userAvatar'] ?? 'https://via.placeholder.com/150',
      following: List<String>.from(map['following'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      dateOfBirth: map['dateOfBirth'] ?? '',
      gender: map['gender'] ?? '',
      phoneCode: map['phoneCode'] ?? '',
      SSN: map['SSN'] ?? '',
      isSubscribed: map['isSubscribed'] ?? false,
      isSubscribedWithCourses: map['isSubscribedWithCourses'] ?? false,
      subscriptionId: map['subscriptionId'] ?? '',
      subscriptionType: map['subscriptionType'] ?? '',
      booksPurchased: List<String>.from(map['booksPurchased'] ?? []),
      blockedUsers: List<String>.from(map['blockedUsers'] ?? []),
      contentFilterLevel: map['contentFilterLevel'] ?? 'medium',
      membershipAgreement:
          Map<String, dynamic>.from(map['membershipAgreement'] ?? {}),
      agreementPdfUrl: map['agreementPdfUrl'],
      isActive: map['isActive'] ?? false,
      lastActiveAt: map['lastActiveAt'] != null
          ? DateTime.parse(map['lastActiveAt'])
          : null,
      referredBy: map['referredBy'],
      hasFreeTrial: map['hasFreeTrial'] ?? false,
    );
  }

  // Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? password, // Retained as per your request
    String? userAvatar,
    List<String>? following,
    List<String>? followers,
    String? phoneNumber,
    String? address,
    String? dateOfBirth,
    String? gender,
    String? phoneCode,
    String? SSN,
    bool? isSubscribed,
    bool? isSubscribedWithCourses,
    String? subscriptionId,
    String? subscriptionType,
    List<String>? booksPurchased,
    List<String>? blockedUsers,
    String? contentFilterLevel,
    Map<String, dynamic>? membershipAgreement,
    String? agreementPdfUrl,
    bool? isActive,
    DateTime? lastActiveAt,
    String? referredBy,
    bool? hasFreeTrial,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password, // Retained as per your request
      userAvatar: userAvatar ?? this.userAvatar,
      following: following ?? this.following,
      followers: followers ?? this.followers,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phoneCode: phoneCode ?? this.phoneCode,
      SSN: SSN ?? this.SSN,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      isSubscribedWithCourses:
          isSubscribedWithCourses ?? this.isSubscribedWithCourses,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      booksPurchased: booksPurchased ?? this.booksPurchased,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      contentFilterLevel: contentFilterLevel ?? this.contentFilterLevel,
      membershipAgreement: membershipAgreement ?? this.membershipAgreement,
      agreementPdfUrl: agreementPdfUrl ?? this.agreementPdfUrl,
      isActive: isActive ?? this.isActive,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      referredBy: referredBy ?? this.referredBy,
      hasFreeTrial: hasFreeTrial ?? this.hasFreeTrial,
    );
  }
}

// PayoutStatus enum
enum PayoutStatus {
  pending('Pending'),
  paid('Paid'),
  rejected('Rejected');

  const PayoutStatus(this.value);
  final String value;

  static PayoutStatus fromString(String value) {
    switch (value) {
      case 'Pending':
        return PayoutStatus.pending;
      case 'Paid':
        return PayoutStatus.paid;
      case 'Rejected':
        return PayoutStatus.rejected;
      default:
        return PayoutStatus.pending;
    }
  }
}

// PayoutType enum
enum PayoutType {
  subscriptionDiscount('SUBSCRIPTION_DISCOUNT'),
  cashPayout('CASH_PAYOUT');

  const PayoutType(this.value);
  final String value;

  static PayoutType fromString(String value) {
    switch (value) {
      case 'SUBSCRIPTION_DISCOUNT':
        return PayoutType.subscriptionDiscount;
      case 'CASH_PAYOUT':
        return PayoutType.cashPayout;
      default:
        return PayoutType.subscriptionDiscount;
    }
  }
}

// UserInfo model
class UserInfoModel {
  final String? id;
  final String? name;
  final String? address;
  final List<String>? blockedUsers;
  final List<String>? booksPurchased;
  final String? dateOfBirth;
  final String? email;
  final String? state;
  final List<String>? followers;
  final List<String>? following;
  final String? gender; // "Male" | "Female" | "Other"
  final bool? isSubscribed;
  final bool? isSubscribedWithCourses;
  final String? contentFilterLevel; // 'low' | 'medium' | 'high'
  final String? city;
  final String? zipCode;
  final String? SSN;
  final String? phoneCode;
  final String? countryCode;
  final String? phoneNumber;
  final String? userAvatar;
  final String? subscriptionId;
  final String? subscriptionType;
  final String? agreementPdfUrl;
  final String? token;
  final DateTime? subscriptionStartDate;
  final DateTime? subscriptionCancelledAt;
  final DateTime? currentPeriodEnd;
  final DateTime? lastRenewedAt;
  final bool? autoRenew;
  final String? referralCode;
  final String? referredBy;
  final double? subscriptionReferralAmount;
  final List<String>? referrals;
  final int? activeDays;
  final int? onTimePayments;
  final DateTime? createdAt;
  final bool? hasFreeTrial;
  UserInfoModel({
    this.id,
    this.name,
    this.address,
    this.blockedUsers,
    this.booksPurchased,
    this.dateOfBirth,
    this.email,
    this.state,
    this.followers,
    this.following,
    this.gender,
    this.isSubscribed,
    this.isSubscribedWithCourses,
    this.contentFilterLevel,
    this.city,
    this.zipCode,
    this.SSN,
    this.phoneCode,
    this.countryCode,
    this.phoneNumber,
    this.userAvatar,
    this.subscriptionId,
    this.subscriptionType,
    this.agreementPdfUrl,
    this.token,
    this.subscriptionStartDate,
    this.subscriptionCancelledAt,
    this.currentPeriodEnd,
    this.lastRenewedAt,
    this.autoRenew,
    this.referralCode,
    this.referredBy,
    this.subscriptionReferralAmount,
    this.referrals,
    this.activeDays,
    this.onTimePayments,
    this.createdAt,
    this.hasFreeTrial,
  });

  // Convert UserInfoModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'blockedUsers': blockedUsers,
      'booksPurchased': booksPurchased,
      'dateOfBirth': dateOfBirth,
      'email': email,
      'state': state,
      'followers': followers,
      'following': following,
      'gender': gender,
      'isSubscribed': isSubscribed,
      'isSubscribedWithCourses': isSubscribedWithCourses,
      'contentFilterLevel': contentFilterLevel,
      'city': city,
      'zipCode': zipCode,
      'SSN': SSN,
      'phoneCode': phoneCode,
      'countryCode': countryCode,
      'phoneNumber': phoneNumber,
      'userAvatar': userAvatar,
      'subscriptionId': subscriptionId,
      'subscriptionType': subscriptionType,
      'agreementPdfUrl': agreementPdfUrl,
      'token': token,
      'subscriptionStartDate': subscriptionStartDate?.toIso8601String(),
      'subscriptionCancelledAt': subscriptionCancelledAt?.toIso8601String(),
      'currentPeriodEnd': currentPeriodEnd?.toIso8601String(),
      'lastRenewedAt': lastRenewedAt?.toIso8601String(),
      'autoRenew': autoRenew,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'subscriptionReferralAmount': subscriptionReferralAmount,
      'referrals': referrals,
      'activeDays': activeDays,
      'onTimePayments': onTimePayments,
      'createdAt': createdAt?.toIso8601String(),
      'hasFreeTrial': hasFreeTrial,
    };
  }

  // Create UserInfoModel from Firestore data
  factory UserInfoModel.fromMap(Map<String, dynamic> map) {
    return UserInfoModel(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      blockedUsers: map['blockedUsers'] != null
          ? List<String>.from(map['blockedUsers'])
          : null,
      booksPurchased: map['booksPurchased'] != null
          ? List<String>.from(map['booksPurchased'])
          : null,
      dateOfBirth: map['dateOfBirth'],
      email: map['email'],
      state: map['state'],
      followers:
          map['followers'] != null ? List<String>.from(map['followers']) : null,
      following:
          map['following'] != null ? List<String>.from(map['following']) : null,
      gender: map['gender'],
      isSubscribed: map['isSubscribed'],
      isSubscribedWithCourses: map['isSubscribedWithCourses'],
      contentFilterLevel: map['contentFilterLevel'],
      city: map['city'],
      zipCode: map['zipCode'],
      SSN: map['SSN'],
      phoneCode: map['phoneCode'],
      countryCode: map['countryCode'],
      phoneNumber: map['phoneNumber'],
      userAvatar: map['userAvatar'],
      subscriptionId: map['subscriptionId'],
      subscriptionType: map['subscriptionType'],
      agreementPdfUrl: map['agreementPdfUrl'],
      token: map['token'],
      subscriptionStartDate: map['subscriptionStartDate'] != null
          ? DateTime.parse(map['subscriptionStartDate'])
          : null,
      subscriptionCancelledAt: map['subscriptionCancelledAt'] != null
          ? DateTime.parse(map['subscriptionCancelledAt'])
          : null,
      currentPeriodEnd: map['currentPeriodEnd'] != null
          ? DateTime.parse(map['currentPeriodEnd'])
          : null,
      lastRenewedAt: map['lastRenewedAt'] != null
          ? DateTime.parse(map['lastRenewedAt'])
          : null,
      autoRenew: map['autoRenew'],
      referralCode: map['referralCode'],
      referredBy: map['referredBy'],
      subscriptionReferralAmount: map['subscriptionReferralAmount']?.toDouble(),
      referrals:
          map['referrals'] != null ? List<String>.from(map['referrals']) : null,
      activeDays: map['activeDays'],
      onTimePayments: map['onTimePayments'],
      createdAt:
          map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
      hasFreeTrial: map['hasFreeTrial'],
    );
  }

  // Create a copy with updated fields
  UserInfoModel copyWith({
    String? id,
    String? name,
    String? address,
    List<String>? blockedUsers,
    List<String>? booksPurchased,
    String? dateOfBirth,
    String? email,
    String? state,
    List<String>? followers,
    List<String>? following,
    String? gender,
    bool? isSubscribed,
    bool? isSubscribedWithCourses,
    String? contentFilterLevel,
    String? city,
    String? zipCode,
    String? SSN,
    String? phoneCode,
    String? countryCode,
    String? phoneNumber,
    String? userAvatar,
    String? subscriptionId,
    String? subscriptionType,
    String? agreementPdfUrl,
    String? token,
    DateTime? subscriptionStartDate,
    DateTime? subscriptionCancelledAt,
    DateTime? currentPeriodEnd,
    DateTime? lastRenewedAt,
    bool? autoRenew,
    String? referralCode,
    String? referredBy,
    double? subscriptionReferralAmount,
    List<String>? referrals,
    int? activeDays,
    int? onTimePayments,
    DateTime? createdAt,
    bool? hasFreeTrial,
  }) {
    return UserInfoModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      booksPurchased: booksPurchased ?? this.booksPurchased,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      email: email ?? this.email,
      state: state ?? this.state,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      gender: gender ?? this.gender,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      isSubscribedWithCourses:
          isSubscribedWithCourses ?? this.isSubscribedWithCourses,
      contentFilterLevel: contentFilterLevel ?? this.contentFilterLevel,
      city: city ?? this.city,
      zipCode: zipCode ?? this.zipCode,
      SSN: SSN ?? this.SSN,
      phoneCode: phoneCode ?? this.phoneCode,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      userAvatar: userAvatar ?? this.userAvatar,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      agreementPdfUrl: agreementPdfUrl ?? this.agreementPdfUrl,
      token: token ?? this.token,
      subscriptionStartDate:
          subscriptionStartDate ?? this.subscriptionStartDate,
      subscriptionCancelledAt:
          subscriptionCancelledAt ?? this.subscriptionCancelledAt,
      currentPeriodEnd: currentPeriodEnd ?? this.currentPeriodEnd,
      lastRenewedAt: lastRenewedAt ?? this.lastRenewedAt,
      autoRenew: autoRenew ?? this.autoRenew,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      subscriptionReferralAmount:
          subscriptionReferralAmount ?? this.subscriptionReferralAmount,
      referrals: referrals ?? this.referrals,
      activeDays: activeDays ?? this.activeDays,
      onTimePayments: onTimePayments ?? this.onTimePayments,
      createdAt: createdAt ?? this.createdAt,
      hasFreeTrial: hasFreeTrial ?? this.hasFreeTrial,
    );
  }
}

// Payout model
class PayoutModel {
  final String id;
  final String referrer;
  final String referrerName;
  final String referee;
  final String refereeName;
  final double amount;
  final int month;
  final int year;
  final PayoutStatus status;
  final PayoutType type;
  final String? rejectionReason;

  PayoutModel({
    required this.id,
    required this.referrer,
    required this.referrerName,
    required this.referee,
    required this.refereeName,
    required this.amount,
    required this.month,
    required this.year,
    required this.status,
    required this.type,
    this.rejectionReason,
  });

  // Convert PayoutModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'referrer': referrer,
      'referrerName': referrerName,
      'referee': referee,
      'refereeName': refereeName,
      'amount': amount,
      'month': month,
      'year': year,
      'status': status.value,
      'type': type.value,
      'rejectionReason': rejectionReason,
    };
  }

  // Create PayoutModel from Firestore data
  factory PayoutModel.fromMap(Map<String, dynamic> map) {
    return PayoutModel(
      id: map['id'] ?? '',
      referrer: map['referrer'] ?? '',
      referrerName: map['referrerName'] ?? '',
      referee: map['referee'] ?? '',
      refereeName: map['refereeName'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      month: map['month'] ?? 0,
      year: map['year'] ?? 0,
      status: PayoutStatus.fromString(map['status'] ?? 'Pending'),
      type: PayoutType.fromString(map['type'] ?? 'SUBSCRIPTION_DISCOUNT'),
      rejectionReason: map['rejectionReason'],
    );
  }

  // Create a copy with updated fields
  PayoutModel copyWith({
    String? id,
    String? referrer,
    String? referrerName,
    String? referee,
    String? refereeName,
    double? amount,
    int? month,
    int? year,
    PayoutStatus? status,
    PayoutType? type,
    String? rejectionReason,
  }) {
    return PayoutModel(
      id: id ?? this.id,
      referrer: referrer ?? this.referrer,
      referrerName: referrerName ?? this.referrerName,
      referee: referee ?? this.referee,
      refereeName: refereeName ?? this.refereeName,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
      status: status ?? this.status,
      type: type ?? this.type,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
