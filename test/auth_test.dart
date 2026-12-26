import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/screens/main_shell.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

Widget _buildTestApp(AuthService authService) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: MainShell(authService: authService),
  );
}

void main() {
  testWidgets('Guest can view Profile, open Login, and continue as guest', (
    WidgetTester tester,
  ) async {
    final authService = MockAuthService(simulatedDelay: Duration.zero);
    addTearDown(authService.dispose);

    await tester.pumpWidget(_buildTestApp(authService));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Guest'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Continue as Guest'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    // Still logged out and able to browse Home.
    expect(authService.isLoggedIn, isFalse);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Pure Water,\nHealthier Life.'), findsOneWidget);
  });

  testWidgets('Login validates inputs, toggles password visibility, and signs in/out', (
    WidgetTester tester,
  ) async {
    final authService = MockAuthService(simulatedDelay: Duration.zero);
    addTearDown(authService.dispose);

    await tester.pumpWidget(_buildTestApp(authService));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Submit empty form to trigger inline validation.
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    // Toggle password visibility.
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    expect(
      tester.widget<EditableText>(
        find.descendant(of: passwordField, matching: find.byType(EditableText)),
      ).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(
        find.descendant(of: passwordField, matching: find.byType(EditableText)),
      ).obscureText,
      isFalse,
    );

    // Wrong password displays friendly error banner.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      MockAuthService.demoEmail,
    );
    await tester.enterText(passwordField, 'WrongPass123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Invalid email or password. Please check your details and try again.',
      ),
      findsOneWidget,
    );

    // Correct demo credentials sign in and update Profile tab.
    await tester.enterText(passwordField, MockAuthService.demoPassword);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(authService.isLoggedIn, isTrue);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text(MockAuthService.demoEmail), findsOneWidget);
    expect(find.text('Califnco Member'), findsOneWidget);

    // Log out with confirmation dialog.
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Log Out'),
      ),
    );
    await tester.pumpAndSettle();

    expect(authService.isLoggedIn, isFalse);
    expect(find.text('Welcome, Guest'), findsOneWidget);
  });

  testWidgets('Registration validates fields and creates a new customer account', (
    WidgetTester tester,
  ) async {
    final authService = MockAuthService(simulatedDelay: Duration.zero);
    addTearDown(authService.dispose);

    await tester.pumpWidget(_buildTestApp(authService));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join Califnco'), findsOneWidget);

    // Invalid inputs show validation errors.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'not-an-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'short',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'different',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Create Account'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Please enter a valid phone number (10–15 digits).'),
      findsOneWidget,
    );
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);

    // Duplicate email rejected gracefully.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Priya Nair',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      MockAuthService.demoEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+91 91234 56789',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SecurePass1!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'SecurePass1!',
    );
    final createButton = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'An account with this email already exists. Please sign in instead.',
      ),
      findsOneWidget,
    );

    // Fresh email registers successfully and updates Profile screen.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'priya.nair@example.com',
    );
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(authService.isLoggedIn, isTrue);
    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('priya.nair@example.com'), findsOneWidget);
    expect(find.text('PN'), findsOneWidget);
  });

  testWidgets('Forgot password screen validates email and confirms reset request', (
    WidgetTester tester,
  ) async {
    final authService = MockAuthService(simulatedDelay: Duration.zero);
    addTearDown(authService.dispose);

    await tester.pumpWidget(_buildTestApp(authService));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset your password'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'customer@example.com',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Send Reset Link'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Link Sent'), findsOneWidget);
    expect(
      find.textContaining('customer@example.com'),
      findsOneWidget,
    );
  });

  testWidgets('Auth screens render cleanly without overflow on a 360x800 phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final authService = MockAuthService(simulatedDelay: Duration.zero);
    addTearDown(authService.dispose);

    await tester.pumpWidget(_buildTestApp(authService));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
