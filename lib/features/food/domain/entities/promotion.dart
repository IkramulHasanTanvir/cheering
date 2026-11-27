import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class Promotion extends Equatable {
  const Promotion({
    required this.code,
    required this.title,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    this.maxDiscount,
    required this.validUntil,
  });
  final String code;
  final String title;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final double? maxDiscount;
  final DateTime validUntil;

  String get displayDiscount {
    if (discountType.toUpperCase() == 'PERCENTAGE' && discountValue > 0) {
      return '${discountValue.toStringAsFixed(0)}% OFF';
    }
    if (discountValue > 0) {
      return '৳${discountValue.toStringAsFixed(0)} OFF';
    }
    return title;
  }

  @override
  List<Object?> get props => [
    code,
    title,
    discountType,
    discountValue,
    minOrderAmount,
    maxDiscount,
    validUntil,
  ];
}
