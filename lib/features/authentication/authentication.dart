/// Public API of the authentication feature.
library;

export 'authentication_module.dart';
export 'authentication_routes.dart';
export 'data/codecs/auth_codecs.dart' show AuthCodecs;
export 'data/sources/device_biometrics.dart' show DeviceBiometrics;
export 'domain/entities/user.dart';
export 'domain/repositories/auth_repository.dart';
export 'presentation/bloc/auth_bloc.dart';
export 'presentation/bloc/auth_event.dart';
export 'presentation/bloc/auth_state.dart';
export 'presentation/widgets/login_prompt_sheet.dart';
