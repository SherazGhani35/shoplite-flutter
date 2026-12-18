import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shoplite/features/auth/domain/entities/user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// The user returned by GET /auth/me.
///
/// Unlike LoginResponseDto, this response has no tokens
@freezed
abstract class UserDto with _$UserDto {
  // Private constructor: lets this freezed class have its own methods
  // (toEntity below).
  const UserDto._();

  // Field names match the JSON keys, so no @JsonKey is needed.
  // /auth/me sends many more fields (age, address, ...); fromJson
  // ignores the keys we don't list here.
  const factory UserDto({
    required int id,
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String image,
  }) = _UserDto;

  /// Builds the DTO from the JSON map dio gives us.
  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  /// Maps API data to the domain entity.
  User toEntity() => User(
    id: id,
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    image: image,
  );
}
