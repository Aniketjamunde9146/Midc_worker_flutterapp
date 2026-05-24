import 'package:app_links/app_links.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:midcworker/helpers/app_routes.dart';
import 'package:midcworker/screens/home/home_screen.dart';
import 'package:midcworker/screens/login/password_reset_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Easy Localization
  await EasyLocalization.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.implicit,
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('mr'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIDC Worker',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,

      // Localization
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),

      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,

      // Fixed null issue here
      builder: (context, child) =>
          _DeepLinkHandler(child: child ?? const SizedBox()),
    );
  }
}

class _DeepLinkHandler extends StatefulWidget {
  final Widget child;

  const _DeepLinkHandler({required this.child});

  @override
  State<_DeepLinkHandler> createState() => _DeepLinkHandlerState();
}

class _DeepLinkHandlerState extends State<_DeepLinkHandler> {
  final _appLinks = AppLinks();

  bool _recoveryHandled = false;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
    _listenAuthState();
  }

  void _initDeepLinks() {
    _appLinks.uriLinkStream.listen((uri) {
      _handleIncomingLink(uri);
    });
  }

  Future<void> _handleIncomingLink(Uri uri) async {
    final fragment = uri.fragment;

    if (fragment.isEmpty) return;

    final params = Uri.splitQueryString(fragment);

    final accessToken = params['access_token'];
    final type = params['type'];

    if (accessToken == null) return;

    await Supabase.instance.client.auth.setSession(accessToken);

    if (type == 'recovery' && !_recoveryHandled) {
      _recoveryHandled = true;

      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        ),
      );
    }
  }

  void _listenAuthState() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery &&
          !_recoveryHandled) {
        _recoveryHandled = true;

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => const ResetPasswordScreen(),
          ),
        );
      }

      if (data.event == AuthChangeEvent.signedIn &&
          !_recoveryHandled) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
          (route) => false,
        );
      }

      if (data.event == AuthChangeEvent.userUpdated) {
        _recoveryHandled = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}