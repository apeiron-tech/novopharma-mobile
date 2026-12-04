// Throwaway check of the N ribbon in the signed-out screens, the loader and
// the confetti. Not part of the app.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:novopharma/controllers/auth_provider.dart';
import 'package:novopharma/design/design.dart';
import 'package:novopharma/firebase_options.dart';
import 'package:novopharma/generated/l10n/app_localizations.dart';
import 'package:novopharma/screens/forgot_password_screen.dart';
import 'package:novopharma/screens/introduction_screen_custom.dart';
import 'package:novopharma/screens/login_screen.dart';
import 'package:novopharma/screens/pending_approval_screen.dart';
import 'package:novopharma/screens/signup_screen.dart';
import 'package:novopharma/screens/welcome_screen.dart';
import 'package:novopharma/theme.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: 'config.env', isOptional: true);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: const _Brand(),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final screens = <String, WidgetBuilder>{
      'Welcome': (_) => const WelcomeScreen(),
      'Login': (_) => const LoginScreen(),
      'Sign up': (_) => const SignupScreen(),
      'Forgot': (_) => const ForgotPasswordScreen(),
      'Pending': (_) => const PendingApprovalScreen(),
      'Onboarding': (_) => const IntroductionScreenCustom(),
    };
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in screens.entries)
                  FilledButton(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: e.value)),
                    child: Text(e.key),
                  ),
                FilledButton.tonal(
                  onPressed: () => celebrate(context),
                  child: const Text('Celebrate'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CapsuleLoader(size: 20),
                CapsuleLoader(size: 28),
                CapsuleLoader(size: 38),
                CapsuleLoader(),
                CapsuleLoader(size: 52),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppGradients.ink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CapsuleLoader(size: 22, left: Colors.white),
                      CapsuleLoader(left: Colors.white, right: AppColors.mint),
                      CapsuleLoader(size: 52, left: Colors.white),
                    ],
                  ),
                  SizedBox(height: 24),
                  BrandLogo(height: 34),
                  SizedBox(height: 20),
                  BrandLogo(height: 38),
                  SizedBox(height: 20),
                  BrandLogo(height: 52),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const BrandLogo(height: 38, onDark: false),
                const BrandGlyph(size: 40),
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    gradient: AppGradients.coral,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: const CapsuleLoader(
                    size: 22,
                    left: Colors.white,
                    right: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
