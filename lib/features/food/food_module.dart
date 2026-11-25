import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/food/data/repositories/remote_food_repository.dart';
import 'package:cheering/features/food/data/sources/food_remote_source.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/reels_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_bloc.dart';
import 'package:cheering/shared/location/delivery_location.dart';

/// Registers the food feature. Its blocs are per screen (factories).
void registerFoodModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => FoodRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<FoodRepository>(
      () => RemoteFoodRepository(
        getIt<FoodRemoteSource>(),
        getIt<CacheService>(),
        getIt<DeliveryLocation>(),
      ),
    )
    ..registerFactory(() => HomeFeedBloc(getIt<FoodRepository>()))
    ..registerFactory(() => RestaurantListBloc(getIt<FoodRepository>()))
    ..registerFactory(() => RestaurantDetailsBloc(getIt<FoodRepository>()))
    ..registerFactory(() => ReelsBloc(getIt<FoodRepository>()));
}
