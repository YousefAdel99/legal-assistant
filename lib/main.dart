import 'package:ai_chatbot/core/services/cashe_helper.dart';
import 'package:ai_chatbot/features/auth/presentation/screens/login_screen.dart';
import 'package:ai_chatbot/features/auth/presentation/screens/signup_screen.dart';
import 'package:ai_chatbot/features/chat/cubit/chat_cubit.dart';
import 'package:ai_chatbot/features/chat/presentation/screens/chat_screen.dart';
import 'package:ai_chatbot/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_chatbot/core/services/dio_helper.dart';
import 'package:ai_chatbot/features/auth/cubit/auth_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init(); // Assuming you have an init method in CacheHelper
  DioHelper.init(); // Initialize Dio with base options
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ChatCubit()), // add this line
      ],
      child: MaterialApp(
        title: 'AI Legal Assistant',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/chat': (context) =>
              const ChatScreen(), // now ChatCubit is available
        },
      ),
    );
  }
}
