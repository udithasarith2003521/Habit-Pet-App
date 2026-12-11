import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

enum AppUpdateState {
  idle,

  /// Not a Shorebird release build (debug run, or built with plain `flutter`).
  unsupported,
  checking,
  upToDate,
  downloading,

  /// A patch has been downloaded and applies on the next app start.
  readyToRestart,
  failed,
}

/// Over-the-air (in-app) updates through Shorebird code push.
///
/// You publish a change with `shorebird patch android`; installed copies
/// download it in the background and apply it after a restart.
class UpdateService extends ChangeNotifier {
  UpdateService({ShorebirdUpdater? updater}) : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  static const _minCheckInterval = Duration(minutes: 30);

  AppUpdateState _state = AppUpdateState.idle;
  int? _currentPatch;
  String? _error;
  DateTime? _lastCheck;

  AppUpdateState get state => _state;
  int? get currentPatch => _currentPatch;
  String? get error => _error;
  bool get isSupported => _updater.isAvailable;

  Future<void> init() async {
    if (!isSupported) {
      _set(AppUpdateState.unsupported);
      return;
    }
    try {
      _currentPatch = (await _updater.readCurrentPatch())?.number;
    } catch (_) {
      // Non-fatal: we just won't show the patch number.
    }
    await checkForUpdates();
  }

  /// [force] skips the throttle (used by the "Check now" button).
  Future<void> checkForUpdates({bool force = false}) async {
    if (!isSupported) {
      _set(AppUpdateState.unsupported);
      return;
    }
    if (_state == AppUpdateState.checking ||
        _state == AppUpdateState.downloading ||
        _state == AppUpdateState.readyToRestart) {
      return;
    }
    final last = _lastCheck;
    if (!force && last != null && DateTime.now().difference(last) < _minCheckInterval) return;
    _lastCheck = DateTime.now();

    _error = null;
    _set(AppUpdateState.checking);
    try {
      final status = await _updater.checkForUpdate();
      if (status == UpdateStatus.outdated) {
        _set(AppUpdateState.downloading);
        await _updater.update();
        _set(AppUpdateState.readyToRestart);
      } else if (status == UpdateStatus.restartRequired) {
        _set(AppUpdateState.readyToRestart);
      } else if (status == UpdateStatus.upToDate) {
        _set(AppUpdateState.upToDate);
      } else {
        _set(AppUpdateState.unsupported);
      }
    } catch (e) {
      _error = e.toString();
      _set(AppUpdateState.failed);
    }
  }

  /// Closes the app so the downloaded patch is used on next launch.
  Future<void> closeAppToApply() => SystemNavigator.pop();

  void _set(AppUpdateState s) {
    _state = s;
    notifyListeners();
  }
}
