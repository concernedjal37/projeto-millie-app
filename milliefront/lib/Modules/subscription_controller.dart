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

  set state(SubscriptionState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    state = SubscriptionLoading();

    try {
      final products = await _subscriptionRepository.getProducts();
      print('Products loaded: $products');
      state = SubscriptionLoaded(products: products);
    } catch (e) {
      state = SubscriptionFailure(message: e.toString());
    }
  }

  Future<List<ProductModel>> getProducts() async {
    return await _subscriptionRepository.getProducts();
  }

  Future<void> subscribe(ProductModel product) async {
    final url = await _subscriptionRepository.subscribe(product);
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    await refreshSubscriptionStatus();
  }

  Future<void> refreshSubscriptionStatus() async {
    try {
      final active = await _subscriptionRepository.hasActiveSubscription();
      if (_hasActivePlan != active) {
        _hasActivePlan = active;
        notifyListeners();
      }
    } catch (_) {}
  }

  void startWatchingSubscription() {
    if (!_isObservingLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      _isObservingLifecycle = true;
    }

    _authSub?.cancel();
    _subscriptionSub?.cancel();

    _authSub = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      _subscriptionSub?.cancel();

      if (user == null) {
        if (_hasActivePlan) {
          _hasActivePlan = false;
          notifyListeners();
        }
        return;
      }

      unawaited(refreshSubscriptionStatus());

      _subscriptionSub = _subscriptionRepository
          .watchActiveSubscription()
          .listen((active) {
            if (_hasActivePlan != active) {
              _hasActivePlan = active;
              notifyListeners();
            }
          });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshSubscriptionStatus());
    }
  }

  @override
  void dispose() {
    if (_isObservingLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
      _isObservingLifecycle = false;
    }
    _authSub?.cancel();
    _subscriptionSub?.cancel();
    super.dispose();
  }
}
