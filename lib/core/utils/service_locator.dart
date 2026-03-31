import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../presentation/bloc/splash/splash_bloc.dart';
import '../network/api_client.dart';
import '../network/token_interceptor.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/membership_remote_datasource.dart';
import '../../data/datasources/masters_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/membership_repository_impl.dart';
import '../../data/repositories/masters_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/masters_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/send_otp_usecase.dart';
import '../../domain/usecases/auth/verify_otp_usecase.dart';
import '../../domain/usecases/membership/submit_membership_usecase.dart';
import '../../domain/usecases/membership/upload_document_usecase.dart';
import '../../domain/usecases/membership/confirm_registration_usecase.dart';
import '../../domain/usecases/masters/get_districts_usecase.dart';
import '../../domain/usecases/masters/get_blocks_usecase.dart';
import '../../domain/usecases/masters/get_gram_panchayats_usecase.dart';
import '../../domain/usecases/masters/get_societies_usecase.dart';
import '../../presentation/bloc/auth/auth_bloc.dart';
import '../../presentation/bloc/membership/membership_bloc.dart';
import '../../presentation/bloc/masters/masters_bloc.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Registers all dependencies.
/// Call [ServiceLocator.init] before [runApp].
class ServiceLocator {
  ServiceLocator._();

  static Future<void> init() async {
    // ── External ──────────────────────────────────────────────────────────
    final sharedPrefs = await SharedPreferences.getInstance();
    sl.registerLazySingleton<SharedPreferences>(() => sharedPrefs);

    sl.registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      ),
    );

    // ── Network ───────────────────────────────────────────────────────────
    // Raw Dio for token refresh (no interceptors to avoid recursion)
    sl.registerLazySingleton<Dio>(() => Dio());

    sl.registerLazySingleton<TokenInterceptor>(
      () => TokenInterceptor(
        secureStorage: sl<FlutterSecureStorage>(),
        dio: sl<Dio>(),
      ),
    );

    ApiClient.instance.init(tokenInterceptor: sl<TokenInterceptor>());
    sl.registerLazySingleton<ApiClient>(() => ApiClient.instance);

    // ── Data Sources ──────────────────────────────────────────────────────
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
    );
    sl.registerLazySingleton<MembershipRemoteDataSource>(
      () => MembershipRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
    );
    sl.registerLazySingleton<MastersRemoteDataSource>(
      () => MastersRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
    );

    // ── Repositories ──────────────────────────────────────────────────────
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl<AuthRemoteDataSource>(),
        secureStorage: sl<FlutterSecureStorage>(),
        sharedPrefs: sl<SharedPreferences>(),
      ),
    );
    sl.registerLazySingleton<MembershipRepository>(
      () => MembershipRepositoryImpl(
        remoteDataSource: sl<MembershipRemoteDataSource>(),
      ),
    );
    sl.registerLazySingleton<MastersRepository>(
      () => MastersRepositoryImpl(
        remoteDataSource: sl<MastersRemoteDataSource>(),
      ),
    );

    // ── Use Cases ─────────────────────────────────────────────────────────
    sl
      ..registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()))
      ..registerLazySingleton(() => SendOtpUseCase(sl<AuthRepository>()))
      ..registerLazySingleton(() => ResendOtpUseCase(sl<AuthRepository>()))
      ..registerLazySingleton(() => VerifyOtpUseCase(sl<AuthRepository>()))
      ..registerLazySingleton(
        () => SubmitMembershipUseCase(sl<MembershipRepository>()),
      )
      ..registerLazySingleton(
        () => UploadDocumentUseCase(sl<MembershipRepository>()),
      )
      ..registerLazySingleton(
        () => ConfirmRegistrationUseCase(sl<MembershipRepository>()),
      )
      ..registerLazySingleton(
        () => GetDistrictsUseCase(sl<MastersRepository>()),
      )
      ..registerLazySingleton(() => GetBlocksUseCase(sl<MastersRepository>()))
      ..registerLazySingleton(
        () => GetGramPanchayatsUseCase(sl<MastersRepository>()),
      )
      ..registerLazySingleton(
        () => GetSocietiesUseCase(sl<MastersRepository>()),
      );

    // ── BLoCs ─────────────────────────────────────────────────────────────

    sl
      ..registerFactory(
        () => SplashBloc(), // ✅ ADD THIS
      )
      ..registerFactory(
        () => AuthBloc(
          loginUseCase: sl<LoginUseCase>(),
          sendOtpUseCase: sl<SendOtpUseCase>(),
          resendOtpUseCase: sl<ResendOtpUseCase>(),
          verifyOtpUseCase: sl<VerifyOtpUseCase>(),
        ),
      )
      ..registerFactory(
        () => MembershipBloc(
          submitMembershipUseCase: sl<SubmitMembershipUseCase>(),
          uploadDocumentUseCase: sl<UploadDocumentUseCase>(),
          confirmRegistrationUseCase: sl<ConfirmRegistrationUseCase>(),
        ),
      )
      ..registerFactory(
        () => MastersBloc(
          getDistrictsUseCase: sl<GetDistrictsUseCase>(),
          getBlocksUseCase: sl<GetBlocksUseCase>(),
          getGramPanchayatsUseCase: sl<GetGramPanchayatsUseCase>(),
          getSocietiesUseCase: sl<GetSocietiesUseCase>(),
        ),
      );
  }
}
