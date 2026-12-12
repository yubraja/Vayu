import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vayu/features/auth/application/signup_event.dart';
import 'package:vayu/features/auth/application/signup_state.dart';
import 'package:vayu/core/network/api_response.dart';
import 'package:vayu/core/models/signup_user.dart';
import 'package:vayu/features/auth/data/auth_repository.dart';
import 'package:vayu/shared/widgets/app_toast.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc() : super(SignUpInitial()) {
    on<SignUpSubmitted>(_onSignUpSubmitted);
  }

  Future<void> _onSignUpSubmitted(
      SignUpSubmitted event, Emitter<SignUpState> emit) async {
    emit(SignUpLoading());
    try {
      final user = SignUpUser(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
      );

      var signupResponse = await AuthService().signup(user);

      if (signupResponse.success) {
        CustomToast.showSuccessMsg('Signup successful');
        APIResponse<bool> requestOtpResponse =
            await AuthService().requestOTP(event.email).timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            emit(SignUpFailure('Request OTP timeout'));
            return APIResponse(success: false, message: 'Request OTP timeout');
          },
        );

        if (requestOtpResponse.success) {
          emit(SignUpSuccess());
        } else {
          emit(SignUpFailure(
              requestOtpResponse.message ?? 'Failed to send OTP'));
        }
      } else {
        emit(SignUpFailure(signupResponse.message ?? 'Signup failed'));
      }
    } catch (e) {
      emit(SignUpFailure(e.toString()));
    }
  }
}
