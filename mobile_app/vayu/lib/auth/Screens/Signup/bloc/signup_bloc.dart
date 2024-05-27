import 'signup_event.dart';
import 'signup_state.dart';
import 'package:vayu/models/user.dart';
import 'package:vayu/provider/authService.dart';
import 'package:vayu/utils/customToast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc() : super(SignUpInitial()) {
    on<SignUpSubmitted>(_onSignUpSubmitted);
  }

  Future<void> _onSignUpSubmitted(
      SignUpSubmitted event, Emitter<SignUpState> emit) async {
    emit(SignUpLoading());
    try {
      final user = User(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
      );

      bool signupSuccess = await AuthService().signup(user);

      if (signupSuccess) {
        CustomToast.showSuccessMsg('Signup successful');

        print(signupSuccess);
        bool requestOtp = await AuthService().requestOTP(event.email);

        if (requestOtp) {
          emit(SignUpSuccess());
        } else {
          emit(SignUpFailure('Failed to send OTP'));
        }
      } else {
        emit(SignUpFailure('Signup failed'));
      }
    } catch (e) {
      emit(SignUpFailure(e.toString()));
    }
  }
}
