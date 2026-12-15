import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:milliefront/Models/Product_model.dart';
import 'package:milliefront/Modules/subscription_repository.dart';
import 'package:milliefront/Modules/subscription_state.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionController extends ChangeNotifier
    with WidgetsBindingObserver {
  final SubscriptionRepository _subscriptionRepository =
      SubscriptionRepository();

  SubscriptionState _state = SubscriptionInitial();
  SubscriptionState get state => _state;

  bool _hasActivePlan = false;
  bool get hasActivePlan => _hasActivePlan;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<bool>? _subscriptionSub;
  bool _isObservingLifecycle = false;
  bool _isDisposed = false;

  set state(SubscriptionState newState) {
    if (_isDisposed) return;
    _state = newState;
    notifyListeners();
  }

  void _setActivePlan(bool active) {
    if (_isDisposed || _hasActivePlan == active) return;
    _hasActivePlan = active;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    state = SubscriptionLoading();

    try {
      final products = await _subscriptionRepository.getProducts();
      if (_isDisposed) return;
      state = SubscriptionLoaded(products: products);
    } catch (e) {
      if (_isDisposed) return;
      state = SubscriptionFailure(message: e.toString());
    }
  }

  Future<List<ProductModel>> getProducts() async {
    return await _subscriptionRepository.getProducts();
  }

  Future<void> subscribe(ProductModel product) async {
    final url = await _subscriptionRepository.subscribe(product);
    final uri = Uri.tryParse(url);
    if (uri == null) {
      throw Exception('URL de assinatura inválida: $url');
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      throw Exception('Não foi possível abrir o checkout.');
    }
  }

  Future<void> refreshSubscriptionStatus() async {
    if (_isDisposed) return;
    if (FirebaseAuth.instance.currentUser == null) {
      _setActivePlan(false);
      return;
    }

    try {
      final active = await _subscriptionRepository.hasActiveSubscription();
      _setActivePlan(active);
    } catch (_) {}
  }

  void startWatchingSubscription() {
    if (_isDisposed) return;

    if (!_isObservingLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      _isObservingLifecycle = true;
    }

    unawaited(_authSub?.cancel());
    unawaited(_subscriptionSub?.cancel());

    _authSub = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      unawaited(_subscriptionSub?.cancel());
      _subscriptionSub = null;

      if (_isDisposed) return;

      if (user == null) {
        _setActivePlan(false);
        return;
      }

      unawaited(refreshSubscriptionStatus());

      _subscriptionSub = _subscriptionRepository
          .watchActiveSubscription()
          .listen(
            (active) => _setActivePlan(active),
            onError: (_) => _setActivePlan(false),
          );
    }, onError: (_) => _setActivePlan(false));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshSubscriptionStatus());
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_isObservingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _isObservingLifecycle = false;
    }
    unawaited(_authSub?.cancel());
    unawaited(_subscriptionSub?.cancel());
    super.dispose();
  }
}
