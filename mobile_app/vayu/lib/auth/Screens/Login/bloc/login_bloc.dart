import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_event.dart';
import 'login_state.dart';
import 'package:vayu/provider/authService.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:vayu/config/apiResponse.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      APIResponse<String> loginResponse =
          await AuthService().login(event.email, event.password).timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          emit(LoginFailure('Login timeout'));
          return APIResponse(success: false, message: 'Login timeout');
        },
      );

      if (loginResponse.success) {
        CustomToast.showSuccessMsg('Login successful');
        emit(LoginSuccess(
            token: loginResponse.data!)); // Pass the token to the success state
      } else {
        emit(LoginFailure(loginResponse.message ?? 'Login failed'));
      }
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }
}
