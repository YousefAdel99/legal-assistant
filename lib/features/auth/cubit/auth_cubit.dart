import 'dart:developer';
import 'package:ai_chatbot/core/services/cashe_helper.dart';
import 'package:ai_chatbot/features/auth/model/signup_model.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:ai_chatbot/core/services/dio_helper.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  /// Check if user is already logged in (call on app start)
 Future<void> checkAuthStatus() async {
  try {
    final token = await CacheHelper.getData(key: 'token');
    final isGuest = await CacheHelper.getData(key: 'isGuest') as bool? ?? false;
    
    if (token != null) {
      emit(AuthSuccess(isGuest: false));
    } else if (isGuest) {
      emit(AuthSuccess(isGuest: true));
    } else {
      emit(AuthLoggedOut());
    }
  } catch (e) {
    log('Error checking auth status: $e');
    emit(AuthLoggedOut()); // fallback
  }
}

  /// Register a new user (regular or lawyer)
  Future<void> signUp(SignUpData data) async {
    emit(AuthLoading());
    try {
      final Map<String, dynamic> body = {
        'username': data.username,
        'email': data.email,
        'password': data.password,
        'birthDate': data.birthDate.toIso8601String(),
        'city': data.city,
        'isLawyer': data.isLawyer,
      };

      if (data.isLawyer) {
        body.addAll({
          'phoneNumber': data.phoneNumber,
          'whatsappNumber': data.whatsappNumber,
          'specialization': data.specialization,
          'address': data.address,
        });
      }

      // final response = await DioHelper.postData(
      //   url: '/register',
      //   data: body,
      // );

      // if (response.statusCode == 200 || response.statusCode == 201) {
      //   final token = response.data['token'];
      //   await CacheHelper.saveData(key: 'token', value: token);
      //   await CacheHelper.saveData(key: 'isGuest', value: false);
      //   emit(AuthSuccess(isGuest: false));
      // } else {
      //   emit(AuthError(message: 'Signup failed: ${response.statusCode}'));
      // }

      emit(AuthSuccess(isGuest: false));
    } catch (e) {
      log('Signup error: $e');
      emit(AuthError(message: e.toString()));
    }
  }

  /// Log in existing user
  Future<void> logIn(String email, String password) async {
    emit(AuthLoading());
    try {
      // final response = await DioHelper.postData(
      //   url: '/login',
      //   data: {'email': email, 'password': password},
      // );

      // if (response.statusCode == 200) {
      //   final token = response.data['token'];
      //   await CacheHelper.saveData(key: 'token', value: token);
      //   await CacheHelper.saveData(key: 'isGuest', value: false);
      //   emit(AuthSuccess(isGuest: false));
      // } else {
      //   emit(AuthError(message: 'Login failed: ${response.statusCode}'));
      // }

      emit(AuthSuccess(isGuest: false));
    } catch (e) {
      log('Login error: $e');
      emit(AuthError(message: e.toString()));
    }
  }

  /// Log in as guest (no credentials)
  Future<void> logInAsGuest() async {
    emit(AuthLoading());
    try {
      // Optionally call a guest endpoint if your backend supports it
      // For now, we just store guest flag
      await CacheHelper.saveData(key: 'isGuest', value: true);
      await CacheHelper.saveData(key: 'token', value: null); // ensure no token
      emit(AuthSuccess(isGuest: true));
    } catch (e) {
      log('Guest login error: $e');
      emit(AuthError(message: e.toString()));
    }
  }

  /// Log out and clear stored data
  Future<void> logOut() async {
    await CacheHelper.clearAllData();
    emit(AuthLoggedOut());
  }
}
