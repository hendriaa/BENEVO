import 'package:flutter/foundation.dart';
import '../../../core/services/auth_session.dart';

enum OperatorRegistrationStatus {
  notRegistered,
  pending,
  rejected,
  approved,
}

class OperatorRegistrationService extends ChangeNotifier {
  OperatorRegistrationService._();

  static final OperatorRegistrationService instance =
      OperatorRegistrationService._();

  OperatorRegistrationStatus _status = OperatorRegistrationStatus.notRegistered;
  bool _isOperatorMode = false;

  String? _fullName;
  String? _nik;
  String? _phoneNumber;
  String? _ktpFileName;
  String? _kkFileName;
  String _rejectionReason =
      'Gambar dari Foto KTP buram, dan Gambar Kartu Keluarga tidak valid';

  OperatorRegistrationStatus get status {
    if (AuthSession.instance.userRole == 'operator') {
      return OperatorRegistrationStatus.approved;
    }
    return _status;
  }

  bool get isOperatorMode => _isOperatorMode;
  String? get fullName => _fullName;
  String? get nik => _nik;
  String? get phoneNumber => _phoneNumber;
  String? get ktpFileName => _ktpFileName;
  String? get kkFileName => _kkFileName;
  String get rejectionReason => _rejectionReason;

  bool submitRegistration({
    required String fullName,
    required String nik,
    required String phoneNumber,
    required String ktpFileName,
    required String kkFileName,
  }) {
    if (!AuthSession.instance.isRegisteredDonatur) {
      return false;
    }
    _fullName = fullName.trim();
    _nik = nik.trim();
    _phoneNumber = phoneNumber.trim();
    _ktpFileName = ktpFileName;
    _kkFileName = kkFileName;
    _status = OperatorRegistrationStatus.pending;
    notifyListeners();
    return true;
  }

  void approveRegistration() {
    _status = OperatorRegistrationStatus.approved;
    notifyListeners();
  }

  void rejectRegistration({String? reason}) {
    if (reason != null && reason.trim().isNotEmpty) {
      _rejectionReason = reason.trim();
    }
    _status = OperatorRegistrationStatus.rejected;
    notifyListeners();
  }

  void resetToForm() {
    _status = OperatorRegistrationStatus.notRegistered;
    notifyListeners();
  }

  void switchToOperatorMode() {
    _isOperatorMode = true;
    notifyListeners();
  }

  void switchToDonorMode() {
    _isOperatorMode = false;
    notifyListeners();
  }

  void clear() {
    _status = OperatorRegistrationStatus.notRegistered;
    _isOperatorMode = false;
    _fullName = null;
    _nik = null;
    _phoneNumber = null;
    _ktpFileName = null;
    _kkFileName = null;
    notifyListeners();
  }
}
