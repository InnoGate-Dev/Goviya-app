import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'authentication/login.dart';
import 'authentication/signup.dart';
import 'l10n/app_localizations.dart';

class Startup extends StatefulWidget {
  const Startup({Key? key}) : super(key: key);

  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  // selectedLanguage is no longer needed here as the language is managed by GoviyaApp
  // String? selectedLanguage; // Remove this line

  // Helper method to get the localized name of the current language
  // String _getCurrentLocalizedLanguageName(BuildContext context) {
  //   final appLocalizations = AppLocalizations.of(context)!;
  //   final currentLocaleCode = Localizations.localeOf(context).languageCode;
  //
  //   switch (currentLocaleCode) {
  //     case 'en':
  //       return appLocalizations.english;
  //     case 'ta':
  //       return appLocalizations.tamil;
  //     case 'si':
  //       return appLocalizations.sinhala;
  //     default:
  //       return appLocalizations.english; // Fallback to English name
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    // Access the localized strings via AppLocalizations.of(context)
    final appLocalizations = AppLocalizations.of(context)!;

    // Set status bar to transparent
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: ShaderMask(
              shaderCallback: (rect) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.6),
                  ],
                ).createShader(rect);
              },
              blendMode: BlendMode.darken,
              child: Image.asset(
                //'assets/images/productsvg.png',
                'assets/images/start123.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // Use localized app title
                        appLocalizations.appTitle, // 'GOVIYA'
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F5505),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        // Use localized tagline
                        appLocalizations
                            .tagline, // 'Empowering farmers with modern solutions'
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  // Title and tagline
                  // Container(
                  //   padding: const EdgeInsets.all(24),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white.withOpacity(0.15),
                  //     borderRadius: BorderRadius.circular(20),
                  //     border: Border.all(
                  //       color: Colors.white.withOpacity(0.2),
                  //       width: 1.5,
                  //     ),
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         // Use localized app title
                  //         appLocalizations.appTitle, // 'GOVIYA'
                  //         style: const TextStyle(
                  //           color: Colors.white,
                  //           fontSize: 40,
                  //           fontWeight: FontWeight.bold,
                  //           letterSpacing: 1.5,
                  //         ),
                  //       ),
                  //       const SizedBox(height: 8),
                  //       Container(
                  //         width: 60,
                  //         height: 4,
                  //         decoration: BoxDecoration(
                  //           color: const Color(0xFF0F5505),
                  //           borderRadius: BorderRadius.circular(10),
                  //         ),
                  //       ),
                  //       const SizedBox(height: 16),
                  //       Text(
                  //         // Use localized tagline
                  //         appLocalizations
                  //             .tagline, // 'Empowering farmers with modern solutions'
                  //         style: const TextStyle(
                  //           color: Colors.white,
                  //           fontSize: 16,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  const Spacer(flex: 5),

                  // Buttons section
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // Use localized welcome message
                              appLocalizations.welcome, // 'Welcome'
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              // Use localized welcome subtitle
                              appLocalizations
                                  .welcomeSubtitle, // 'Connect with local farmers and vendors'
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Login button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF5C8D69),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  // Use localized Login button text
                                  appLocalizations.login, // 'Login'
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Register button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => const SignupScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  // Use localized Register button text
                                  appLocalizations.register, // 'Register'
                                  style: const TextStyle(
                                    color: Color(0xFF5C8D69),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // // Language dropdown
                  // Center(
                  //   child: DropdownButton<String>(
                  //     // The 'value' should now be the localized name of the currently selected language
                  //     value: _getCurrentLocalizedLanguageName(context),
                  //     hint: Text(
                  //       appLocalizations.languageSelect, // Localized 'Language' hint
                  //       style: TextStyle(
                  //         color: Colors.white.withOpacity(0.8),
                  //         fontSize: 14,
                  //       ),
                  //     ),
                  //     // Define each DropdownMenuItem with its localized text and corresponding locale
                  //     items: [
                  //       DropdownMenuItem<String>(
                  //         value: appLocalizations.english, // Value is the localized string
                  //         child: Text(
                  //           appLocalizations.english, // Display the localized string
                  //           style: TextStyle(
                  //             color: Colors.white.withOpacity(0.8),
                  //             fontSize: 14,
                  //           ),
                  //         ),
                  //         onTap: () {
                  //           // Call the setLocale method on GoviyaApp to change the language
                  //           GoviyaApp.of(context)?.setLocale(const Locale('en', ''));
                  //         },
                  //       ),
                  //       DropdownMenuItem<String>(
                  //         value: appLocalizations.sinhala,
                  //         child: Text(
                  //           appLocalizations.sinhala,
                  //           style: TextStyle(
                  //             color: Colors.white.withOpacity(0.8),
                  //             fontSize: 14,
                  //           ),
                  //         ),
                  //         onTap: () {
                  //           GoviyaApp.of(context)?.setLocale(const Locale('si', ''));
                  //         },
                  //       ),
                  //       DropdownMenuItem<String>(
                  //         value: appLocalizations.tamil,
                  //         child: Text(
                  //           appLocalizations.tamil,
                  //           style: TextStyle(
                  //             color: Colors.white.withOpacity(0.8),
                  //             fontSize: 14,
                  //           ),
                  //         ),
                  //         onTap: () {
                  //           GoviyaApp.of(context)?.setLocale(const Locale('ta', ''));
                  //         },
                  //       ),
                  //     ],
                  //     // onChanged is not strictly necessary when using onTap for immediate changes,
                  //     // but if you have other logic tied to selection, you can keep it.
                  //     onChanged: (String? newValue) {
                  //       // The actual language change is handled by onTap of DropdownMenuItem.
                  //       // You can remove this onChanged if no other logic is needed here.
                  //     },
                  //     dropdownColor: Colors.black.withOpacity(0.8),
                  //     underline: const SizedBox(),
                  //   ),
                  // ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
