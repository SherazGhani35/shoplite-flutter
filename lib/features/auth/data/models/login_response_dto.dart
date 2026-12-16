import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';

part 'login_response_dto.freezed.dart'; // copyWith, ==, toString
part 'login_response_dto.g.dart'; // fromJson, toJson

@freezed
abstract class LoginResponseDto with _$LoginResponseDto {
  // Private constructor: lets this freezed class have its own methods
  // (toEntity below).

  const LoginResponseDto._();

  // Field names match the JSON keys, so no @JsonKey is needed.
  const factory LoginResponseDto({
    required int id,
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String image,
    required String accessToken,
    required String refreshToken,
  }) = _LoginResponseDto;

  /// Builds the DTO from the JSON map dio gives us.
  factory LoginResponseDto.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseDtoFromJson(json);

  /// Maps API data to the domain entity. Tokens stay in the data layer.
  User toEntity() => User(
    id: id,
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    image: image,
  );
}
