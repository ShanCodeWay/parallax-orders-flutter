import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/load_state.dart';
import '../model/tracking_model.dart';
import '../repository/tracking_repository.dart';

/// Keeps the tracking screen in sync with the live order data.
class TrackingViewModel extends ChangeNotifier {
  TrackingViewModel(this._repository, this.orderNumber);

  final TrackingRepository _repository;
  final String orderNumber;

  LoadState state = LoadState.loading;
  TrackingModel? tracking;
  String? errorMessage;

  StreamSubscription<TrackingModel>? _subscription;

  /// Starts (or restarts) listening to the order. Used for the first load and for Retry.
  void start() {
    _subscription?.cancel();
    state = LoadState.loading;
    errorMessage = null;
    notifyListeners();

    _subscription = _repository.watch(orderNumber).listen(
      (value) {
        tracking = value;
        errorMessage = null;
        state = LoadState.success;
        notifyListeners();
      },
      onError: (Object error) {
        errorMessage = friendlyMessage(
          error,
          fallback: 'Could not load tracking details. Please try again.',
        );
        state = LoadState.error;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}