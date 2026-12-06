import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'features/gallery/presentation/bloc/gallery_bloc.dart';
import 'features/gallery/presentation/bloc/gallery_event.dart';
import 'features/gallery/presentation/pages/gallery_home_page.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';
import 'features/settings/presentation/cubit/theme_state.dart';
import 'features/vault/presentation/bloc/vault_bloc.dart';
import 'features/vault/presentation/bloc/vault_state.dart';
import 'features/vault/presentation/pages/vault_lock_page.dart';

class GalleryPlusDvApp extends StatefulWidget {
  const GalleryPlusDvApp({super.key});

  @override
  State<GalleryPlusDvApp> createState() => _GalleryPlusDvAppState();
}

class _GalleryPlusDvAppState extends State<GalleryPlusDvApp> {
  bool _appUnlocked = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
        BlocProvider<GalleryBloc>(
          create: (_) => sl<GalleryBloc>()..add(const LoadGalleryRequested()),
        ),
        BlocProvider<VaultBloc>(create: (_) => sl<VaultBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            home: themeState.appLockEnabled && !_appUnlocked
                ? BlocBuilder<VaultBloc, VaultState>(
                    builder: (context, vaultState) {
                      if (vaultState.status == VaultStatus.unlocked) {
                        return const GalleryHomePage();
                      }
                      return VaultLockPage(
                        title: AppConstants.appName,
                        allowBack: false,
                        onUnlocked: () {
                          setState(() => _appUnlocked = true);
                        },
                      );
                    },
                  )
                : const GalleryHomePage(),
          );
        },
      ),
    );
  }
}
