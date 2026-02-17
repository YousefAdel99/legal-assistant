import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_chatbot/features/auth/cubit/auth_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    // Trigger auth check after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthCubit>().checkAuthStatus();
    });

    // Fallback timeout in case cubit never emits (e.g., due to bug)
    _timeoutTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // Cancel timeout once we get a state
        _timeoutTimer?.cancel();

        if (state is AuthSuccess) {
          if (state.isGuest) {
            Navigator.pushReplacementNamed(context, '/chat');
          } else {
            Navigator.pushReplacementNamed(context, '/home');
          }
        } else if (state is AuthLoggedOut || state is AuthError) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        // AuthInitial is ignored (still loading)
      },
      child: const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}