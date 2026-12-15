// ignore: file_names
import 'dart:convert';

class ProductModel {
  final String id;
  final String name;
  final String? description;
  final String interval;
  final String currency;
  final int amount;
  final String priceId; 

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.interval,
    required this.currency,
    required this.amount,
    required this.priceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': {'interval': interval, 'currency': currency, 'amount': amount},
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      interval: map['price']['interval'] as String,
      currency: map['price']['currency'] as String,
      amount: map['price']['unit_amount'] as int,
      priceId: map['price']['id'] as String,
    );
  }
  String toJson() => json.encode(toMap());

  factory ProductModel.fromJson(String source) =>
      ProductModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
