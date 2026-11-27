import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';

@immutable
final class ReelsPageInfo extends Equatable {
  const ReelsPageInfo({
    required this.total,
    required this.limit,
    required this.offset,
    required this.page,
    required this.hasMore,
  });
  final int total;
  final int limit;
  final int offset;
  final int page;
  final bool hasMore;

  @override
  List<Object?> get props => [total, limit, offset, page, hasMore];
}

@immutable
final class Reel extends Equatable {
  const Reel({
    required this.id,
    required this.videoUrl,
    this.thumbnailUrl,
    this.caption,
    required this.durationSeconds,
    required this.restaurant,
    this.menuItem,
    required this.createdAt,
  });
  final String id;
  final String videoUrl;
  final String? thumbnailUrl;
  final String? caption;
  final int durationSeconds;
  final Restaurant restaurant;
  final MenuItem? menuItem;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    videoUrl,
    thumbnailUrl,
    caption,
    durationSeconds,
    restaurant,
    menuItem,
    createdAt,
  ];
}

@immutable
final class ReelsPage extends Equatable {
  const ReelsPage({required this.reels, required this.meta});
  final List<Reel> reels;
  final ReelsPageInfo meta;

  @override
  List<Object?> get props => [reels, meta];
}
