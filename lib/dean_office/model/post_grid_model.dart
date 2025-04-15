class PostGridResponse {
  final String id;
  final String status;
  final DateTime sendDate;
  final ContactInfo from;
  final ContactInfo to;
  final Map<String, dynamic> metadata;

  PostGridResponse({
    required this.id,
    required this.status,
    required this.sendDate,
    required this.from,
    required this.to,
    required this.metadata,
  });

  factory PostGridResponse.fromJson(Map<String, dynamic> json) {
    return PostGridResponse(
      id: json['id'],
      status: json['status'],
      sendDate: DateTime.parse(json['sendDate']),
      from: ContactInfo.fromJson(json['from']),
      to: ContactInfo.fromJson(json['to']),
      metadata: json['metadata'],
    );
  }
}

class ContactInfo {
  final String id;
  final String addressLine1;
  final String city;
  final String postalOrZip;
  final String country;

  ContactInfo({
    required this.id,
    required this.addressLine1,
    required this.city,
    required this.postalOrZip,
    required this.country,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      id: json['id'],
      addressLine1: json['addressLine1'],
      city: json['city'],
      postalOrZip: json['postalOrZip'],
      country: json['countryCode'],
    );
  }
}
