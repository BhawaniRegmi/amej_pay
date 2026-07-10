// lib/models/kyc_models.dart
class KycDocumentType {
  final String code;
  final String name;
  final bool requiresBack;
  final bool isActive;
  final int order;

  KycDocumentType({
    required this.code,
    required this.name,
    required this.requiresBack,
    required this.isActive,
    required this.order,
  });

  factory KycDocumentType.fromJson(Map<String, dynamic> json) {
    return KycDocumentType(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      requiresBack: json['requires_back'] ?? false,
      isActive: json['is_active'] ?? true,
      order: json['order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'requires_back': requiresBack,
      'is_active': isActive,
      'order': order,
    };
  }
}

class UserKyc {
  final String status;
  final bool isKycVerified;
  final List<KycDocument>? documents;
  final String? remarks;
  final String? reviewer;
  final DateTime? submittedAt;
  final DateTime? verifiedAt;
  final Map<String, dynamic>? limits;

  UserKyc({
    required this.status,
    required this.isKycVerified,
    this.documents,
    this.remarks,
    this.reviewer,
    this.submittedAt,
    this.verifiedAt,
    this.limits,
  });

  factory UserKyc.fromJson(Map<String, dynamic> json) {
    List<KycDocument>? docs;
    if (json['documents'] != null) {
      docs = (json['documents'] as List)
          .map((doc) => KycDocument.fromJson(doc))
          .toList();
    }

    return UserKyc(
      status: json['status'] ?? 'not_submitted',
      isKycVerified: json['is_kyc_verified'] ?? false,
      documents: docs,
      remarks: json['remarks'],
      reviewer: json['reviewer'],
      submittedAt: json['submitted_at'] != null
          ? DateTime.parse(json['submitted_at'])
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'])
          : null,
      limits: json['limits'],
    );
  }
}

class KycDocument {
  final String id;
  final String documentType;
  final String documentNumber;
  final String frontImage;
  final String? backImage;
  final DateTime? uploadedAt;

  KycDocument({
    required this.id,
    required this.documentType,
    required this.documentNumber,
    required this.frontImage,
    this.backImage,
    this.uploadedAt,
  });

  factory KycDocument.fromJson(Map<String, dynamic> json) {
    return KycDocument(
      id: json['id']?.toString() ?? '',
      documentType: json['document_type'] ?? '',
      documentNumber: json['document_number'] ?? '',
      frontImage: json['front_image'] ?? '',
      backImage: json['back_image'],
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_type': documentType,
      'document_number': documentNumber,
      'front_image': frontImage,
      'back_image': backImage,
      'uploaded_at': uploadedAt?.toIso8601String(),
    };
  }
}




























