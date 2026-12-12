import 'package:flutter_bloc/flutter_bloc.dart';
import './login_event.dart';
import './login_state.dart';
import 'package:vayu/features/auth/data/auth_repository.dart';
import 'package:vayu/shared/widgets/app_toast.dart';
import 'package:vayu/core/network/api_response.dart';
import 'package:vayu/core/models/user.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      APIResponse<User> loginResponse =
          await AuthService().login(event.email, event.password).timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          emit(LoginFailure('Login timeout'));
          return APIResponse(success: false, message: 'Login timeout');
        },
      );

      if (loginResponse.success) {
        CustomToast.showSuccessMsg('Login successful');
        emit(LoginSuccess(user: loginResponse.data!));
      } else {
        emit(LoginFailure(loginResponse.message ?? 'Login failed'));
      }
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }
}
