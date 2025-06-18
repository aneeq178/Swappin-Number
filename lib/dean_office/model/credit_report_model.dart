class CreditReportResponse {
  final CreditReportResult result;

  CreditReportResponse({required this.result});

  factory CreditReportResponse.fromJson(Map<String, dynamic> json) {
    return CreditReportResponse(
      result: CreditReportResult.fromJson(json['result']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'result': result.toJson(),
    };
  }
}

class CreditReportResult {
  final CreditScores scores;
  final CreditIssues issues;

  CreditReportResult({
    required this.scores,
    required this.issues,
  });

  factory CreditReportResult.fromJson(Map<String, dynamic> json) {
    return CreditReportResult(
      scores: CreditScores.fromJson(json['scores']),
      issues: CreditIssues.fromJson(json['issues']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scores': scores.toJson(),
      'issues': issues.toJson(),
    };
  }
}

class CreditScores {
  final int? experianScore;
  final int? equifaxScore;
  final int? transunionScore;

  CreditScores({
    this.experianScore,
    this.equifaxScore,
    this.transunionScore,
  });

  factory CreditScores.fromJson(Map<String, dynamic> json) {
    return CreditScores(
      experianScore: json['experianScore'],
      equifaxScore: json['equifaxScore'],
      transunionScore: json['transunionScore'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'experianScore': experianScore,
      'equifaxScore': equifaxScore,
      'transunionScore': transunionScore,
    };
  }

  @override
  String toString() {
    return 'CreditScores(experianScore: $experianScore, equifaxScore: $equifaxScore, transunionScore: $transunionScore)';
  }
}

class CreditIssues {
  final List<CreditIssue> transunionIssues;
  final List<CreditIssue> experianIssues;
  final List<CreditIssue> equifaxIssues;

  CreditIssues({
    required this.transunionIssues,
    required this.experianIssues,
    required this.equifaxIssues,
  });

  factory CreditIssues.fromJson(Map<String, dynamic> json) {
    return CreditIssues(
      transunionIssues: (json['transunionIssues'] as List)
          .map((issue) => CreditIssue.fromJson(issue))
          .toList(),
      experianIssues: (json['experianIssues'] as List)
          .map((issue) => CreditIssue.fromJson(issue))
          .toList(),
      equifaxIssues: (json['equifaxIssues'] as List)
          .map((issue) => CreditIssue.fromJson(issue))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transunionIssues':
          transunionIssues.map((issue) => issue.toJson()).toList(),
      'experianIssues': experianIssues.map((issue) => issue.toJson()).toList(),
      'equifaxIssues': equifaxIssues.map((issue) => issue.toJson()).toList(),
    };
  }
}

class CreditIssue {
  final String creditor;
  final String? accountNumber;
  final String issue;
  final String severity;
  final String recommendation;

  CreditIssue({
    required this.creditor,
    this.accountNumber,
    required this.issue,
    required this.severity,
    required this.recommendation,
  });

  factory CreditIssue.fromJson(Map<String, dynamic> json) {
    return CreditIssue(
      creditor: json['creditor'] ?? '',
      accountNumber: json['accountNumber'],
      issue: json['issue'] ?? '',
      severity: json['severity'] ?? '',
      recommendation: json['recommendation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'creditor': creditor,
      'accountNumber': accountNumber,
      'issue': issue,
      'severity': severity,
      'recommendation': recommendation,
    };
  }
}
