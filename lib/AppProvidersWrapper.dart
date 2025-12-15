
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/child_provider.dart';
import 'providers/vaccination_provider.dart';
import 'providers/growth_provider.dart';
import 'providers/notification_provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';


class AppProvidersWrapper extends StatelessWidget {
  final Widget child;

  const AppProvidersWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
      
        Provider<StorageService>(
          create: (_) => StorageService(),
          lazy: false,
        ),
        Provider<ApiService>(
          create: (_) => ApiService(),
          lazy: false,
        ),

        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            apiService: context.read<ApiService>(),
            storageService: context.read<StorageService>(),
          ),
          lazy: false, 
        ),

        ChangeNotifierProxyProvider<AuthProvider, ChildProvider>(
          create: (context) => ChildProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (context, auth, previous) =>
              previous ?? ChildProvider(
                apiService: context.read<ApiService>(),
              ),
        ),

        ChangeNotifierProxyProvider<AuthProvider, VaccinationProvider>(
          create: (context) => VaccinationProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (context, auth, previous) =>
              previous ?? VaccinationProvider(
                apiService: context.read<ApiService>(),
              ),
        
        ChangeNotifierProxyProvider<AuthProvider, GrowthProvider>(
          create: (context) => GrowthProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (context, auth, previous) =>
              previous ?? GrowthProvider(
                apiService: context.read<ApiService>(),
              ),
        ),

        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (context) => NotificationProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (context, auth, previous) =>
              previous ?? NotificationProvider(
                apiService: context.read<ApiService>(),
              ),
        ),
      ],
      child: child,
    );
  }
}