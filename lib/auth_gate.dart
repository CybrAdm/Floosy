import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flosy/login_page/login_screen.dart';
import 'package:flosy/home_page/nav_bar.dart';
import 'package:flosy/home_page/cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';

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
      return _LoggedInShell(uid: _user!.uid);
    }

    return const LoginScreen();
  }
}

class _LoggedInShell extends StatefulWidget {
  const _LoggedInShell({required this.uid});

  final String uid;

  @override
  State<_LoggedInShell> createState() => _LoggedInShellState();
}

class _LoggedInShellState extends State<_LoggedInShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeCubit>().loadForUser(widget.uid);
      context.read<BudgetCubit>().loadForUser(widget.uid);
      context.read<ProfileCubit>().loadForUser(widget.uid);
    });
  }

  @override
  void didUpdateWidget(covariant _LoggedInShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      context.read<HomeCubit>().loadForUser(widget.uid);
      context.read<BudgetCubit>().loadForUser(widget.uid);
      context.read<ProfileCubit>().loadForUser(widget.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const NavBar();
  }
}
