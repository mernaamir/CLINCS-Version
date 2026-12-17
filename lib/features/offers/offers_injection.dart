import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/offer_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/data/repositories/offer_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_offer_data_source.dart';

void registerOffersDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<OfferRemoteDataSource>(
      () => ApiOfferDataSource(sl(), sl()),
    )
    ..registerLazySingleton<OfferRepository>(() => OfferRepositoryImpl(sl()))
    // One per session, loaded with the branch like the other pages.
    ..registerLazySingleton<OffersCubit>(() => OffersCubit(sl(), sl(), sl()))
    ..registerFactory<AdsCubit>(() => AdsCubit(sl(), sl()));
}
