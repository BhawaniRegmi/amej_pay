// lib/models/mpin_models.dart

// lib/model/mpin_model.dart

class MpinStatusResponse {
  final bool hasMpin;
  final String? message;

  MpinStatusResponse({required this.hasMpin, this.message});

  factory MpinStatusResponse.fromJson(Map<String, dynamic> json) {
    return MpinStatusResponse(
      hasMpin: json['has_mpin'] ?? false,
      message: json['message'],
    );
  }
}

class MpinSetResponse {
  final bool success;
  final String message;

  MpinSetResponse({required this.success, required this.message});

  factory MpinSetResponse.fromJson(Map<String, dynamic> json) {
    return MpinSetResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class MpinChangeResponse {
  final bool success;
  final String message;

  MpinChangeResponse({required this.success, required this.message});

  factory MpinChangeResponse.fromJson(Map<String, dynamic> json) {
    return MpinChangeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class MpinVerifyResponse {
  final bool success;
  final bool valid;
  final String message;

  MpinVerifyResponse({
    required this.success,
    required this.valid,
    required this.message,
  });

  factory MpinVerifyResponse.fromJson(Map<String, dynamic> json) {
    return MpinVerifyResponse(
      success: json['success'] ?? false,
      valid: json['valid'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

String? validateMpin(String? mpin) {
  if (mpin == null || mpin.isEmpty) {
    return 'Please enter your MPIN';
  }

  if (mpin.length != 6) {
    return 'MPIN must be exactly 6 digits';
  }

  if (!RegExp(r'^\d{6}$').hasMatch(mpin)) {
    return 'MPIN must contain only digits';
  }

  if (_isWeakPin(mpin)) {
    return 'This MPIN is too weak. Please choose a different one.';
  }

  return null;
}

bool _isWeakPin(String mpin) {
  final allSamePattern = RegExp(r'^(\d)\1{5}$');
  if (allSamePattern.hasMatch(mpin)) {
    return true;
  }

  const weakPins = [
    '123456',
    '654321',
    '000000',
    '111111',
    '222222',
    '333333',
    '444444',
    '555555',
    '666666',
    '777777',
    '888888',
    '999999',
  ];
  if (weakPins.contains(mpin)) {
    return true;
  }

  return false;
}
