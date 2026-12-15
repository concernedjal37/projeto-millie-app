import 'package:milliefront/Models/Product_model.dart';

abstract class SubscriptionState {}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final List<ProductModel> products;

  SubscriptionLoaded({required this.products});
}

class SubscriptionFailure extends SubscriptionState {
  final String message;

  SubscriptionFailure({required this.message});
}
