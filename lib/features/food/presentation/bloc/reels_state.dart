import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/reels_query.dart';

enum ReelsStatus { initial, loading, success, failure }

@immutable
final class ReelsState extends Equatable {
  const ReelsState({
    this.status = ReelsStatus.initial,
    this.reels = const [],
    this.meta,
    this.query = const ReelsQuery(),
    this.isLoadingMore = false,
    this.failure,
  });

  final ReelsStatus status;
  final List<Reel> reels;
  final ReelsPageInfo? meta;
  final ReelsQuery query;
  final bool isLoadingMore;
  final AppException? failure;

  bool get hasMore => meta?.hasMore ?? false;

  ReelsState copyWith({
    ReelsStatus? status,
    List<Reel>? reels,
    ReelsPageInfo? meta,
    ReelsQuery? query,
    bool? isLoadingMore,
    AppException? failure,
  }) => ReelsState(
    status: status ?? this.status,
    reels: reels ?? this.reels,
    meta: meta ?? this.meta,
    query: query ?? this.query,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    reels,
    meta,
    query,
    isLoadingMore,
    failure,
  ];
}
