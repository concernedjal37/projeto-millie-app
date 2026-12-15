import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:milliefront/Models/Product_model.dart';

class SubscriptionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<ProductModel>> getProducts() async {
    final response = await _firestore.collection('products').get();
    final products = response.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
    for (var product in products) {
      final prices = await _firestore
          .collection('products')
          .doc(product['id'])
          .collection('prices')
          .where('active', isEqualTo: true)
          .get();
      if (prices.docs.isNotEmpty) {
        final price = {"id": prices.docs[0].id, ...prices.docs[0].data()};
        product['price'] = price;
      }
    }
    return products.map((product) => ProductModel.fromMap(product)).toList();
  }

  Future<String> subscribe(ProductModel product) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw StateError('Usuário não autenticado no Firebase Auth.');
    }

    final docRef = await _firestore
        .collection('customers')
        .doc(currentUser.uid)
        .collection('checkout_sessions')
        .add({
          'price': product.priceId,
          'success_url': 'https://millie.app/checkout/success',
          'cancel_url': 'https://millie.app/checkout/cancel',
        });

    final completer = Completer<String>();
    StreamSubscription<DocumentSnapshot>? sub;

    sub = docRef.snapshots().listen(
      (snap) {
        final data = snap.data();
        if (data == null) return;

        final error = data['error'];
        if (error != null) {
          final message = error is Map<String, dynamic>
              ? (error['message']?.toString() ?? error.toString())
              : error.toString();
          if (!completer.isCompleted) {
            completer.completeError(Exception('Erro no Checkout: $message'));
          }
          unawaited(sub?.cancel());
          return;
        }

        final url = data['url'] as String?;
        if (url != null && url.isNotEmpty) {
          if (!completer.isCompleted) {
            completer.complete(url);
          }
          unawaited(sub?.cancel());
        }
      },
      onError: (Object err, StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(err, stackTrace);
        }
        unawaited(sub?.cancel());
      },
    );

    try {
      return await completer.future.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      unawaited(sub.cancel());
      throw TimeoutException(
        'Tempo esgotado aguardando a URL de checkout do Stripe.',
      );
    }
  }

  Future<bool> hasActiveSubscription() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return false;
    }

    final snapshot = await _firestore
        .collection('customers')
        .doc(currentUser.uid)
        .collection('subscriptions')
        .where('status', whereIn: ['active', 'trialing'])
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  Stream<bool> watchActiveSubscription() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value(false);
    }

    return _firestore
        .collection('customers')
        .doc(currentUser.uid)
        .collection('subscriptions')
        .where('status', whereIn: ['active', 'trialing'])
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }
}
