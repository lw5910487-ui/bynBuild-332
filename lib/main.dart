import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/developer_screen.dart';
import 'state/app_state.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF090A0D),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF050507),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const StudentAffairsApp());
}

class StudentAffairsApp extends StatelessWidget {
  const StudentAffairsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _rootNavigatorKey,
          title: 'نظام شؤون الطلاب – المعهد المهني الصناعي جول مسحة',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              children: [
                Positioned.fill(child: child ?? const SizedBox.shrink()),
                if (state.isLoggedIn)
                  Positioned(
                    left: 14,
                    bottom: 86,
                    child: SafeArea(
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        elevation: 5,
                        borderRadius: BorderRadius.circular(28),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: state.toggleThemeMode,
                          child: Padding(
                            padding: const EdgeInsets.all(11),
                            child: Icon(state.isLightMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded, size: 21, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.isLoggedIn)
                  Positioned(
                    right: 14,
                    bottom: 86,
                    child: SafeArea(
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        elevation: 5,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'معلومات المطور والتواصل',
                          icon: Icon(Icons.workspace_premium, color: Theme.of(context).colorScheme.primary),
                          onPressed: () {
                            final navigator = _rootNavigatorKey.currentState;
                            if (navigator != null) {
                              navigator.push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const DeveloperScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          theme: AppThemes.forUser(state.currentUser, lightMode: state.isLightMode),
          home: state.isLoggedIn ? const HomeScreen() : const LoginScreen(),
        );
      },
    );
  }
}
