import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flosy/login_page/login_screen.dart';
import 'package:flosy/home_page/nav_bar.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit.dart';
import 'package:flosy/biometric_service.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/app_colors.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  User? _user;
  bool _ready = false;
  StreamSubscription<User?>? _subscription;
  Timer? _nullDebounce;

  @override
  void initState() {
    super.initState();
    _subscription = FirebaseAuth.instance.authStateChanges().listen(_onAuth);
    _onAuth(FirebaseAuth.instance.currentUser);
  }

  void _onAuth(User? user) {
    _nullDebounce?.cancel();

    if (user != null && _user?.uid == user.uid) {
      _user = user;
      _ready = true;
      return;
    }

    if (user == null && _user != null) {
      _nullDebounce = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        _commit(FirebaseAuth.instance.currentUser);
      });
      return;
    }

    if (user == null && kIsWeb && !_ready) {
      _nullDebounce = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        _commit(FirebaseAuth.instance.currentUser);
      });
      return;
    }

    _commit(user);
  }

  void _commit(User? user) {
    if (!mounted) return;
    if (user != null && _user?.uid == user.uid) {
      _user = user;
      _ready = true;
      return;
    }
    final wasLoggedIn = _user != null;
    setState(() {
      _user = user;
      _ready = true;
    });
    if (user == null && wasLoggedIn) {
      context.read<HomeCubit>().onLoggedOut();
      context.read<BudgetCubit>().onLoggedOut();
      context.read<ProfileCubit>().onLoggedOut();
    }
  }

  @override
  void dispose() {
    _nullDebounce?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user != null) {
      return _LoggedInShell(key: ValueKey(_user!.uid), uid: _user!.uid);
    }

    return const LoginScreen();
  }
}

class _LoggedInShell extends StatefulWidget {
  const _LoggedInShell({required this.uid, required ValueKey<String> key});

  final String uid;

  @override
  State<_LoggedInShell> createState() => _LoggedInShellState();
}

class _LoggedInShellState extends State<_LoggedInShell> {
  static bool get _needsLock {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool _unlocked = !_needsLock;
  bool _checkingLock = _needsLock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadUserData();
      _unlockIfNeeded();
    });
  }

  void _loadUserData() {
    context.read<HomeCubit>().loadForUser(widget.uid);
    context.read<BudgetCubit>().loadForUser(widget.uid);
    context.read<ProfileCubit>().loadForUser(widget.uid);
  }

  Future<void> _unlockIfNeeded() async {
    if (!_needsLock) return;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    final biometric = BiometricService();
    if (!await biometric.canUseBiometrics()) {
      if (!mounted) return;
      setState(() {
        _unlocked = true;
        _checkingLock = false;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _checkingLock = false);
    await _tryUnlock();
  }

  Future<void> _tryUnlock() async {
    final t = appTranslations[context.read<LanguageCubit>().state.code]!;
    final ok = await BiometricService().authenticate(
      reason: t['biometricReason']!,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _unlocked = true);
    }
  }

  @override
  void didUpdateWidget(covariant _LoggedInShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _loadUserData();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingLock || !_unlocked) {
      final isDark = context.watch<ThemeCubit>().state;
      final t = appTranslations[context.watch<LanguageCubit>().state.code]!;
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        body: Center(
          child: _checkingLock
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fingerprint,
                      size: 72,
                      color: isDark ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t['biometricReason']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _tryUnlock,
                      child: Text(t['unlockApp']!),
                    ),
                  ],
                ),
        ),
      );
    }
    return const NavBar();
  }
}
