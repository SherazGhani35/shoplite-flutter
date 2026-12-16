import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/features/auth/data/models/login_response_dto.dart';

void main() {
  // Same shape as the real POST /auth/login response (tokens shortened).
  // `gender` is included on purpose: the DTO must ignore unknown keys.
  final json = <String, dynamic>{
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'access-token',
    'refreshToken': 'refresh-token',
  };

  group('LoginResponseDto', () {
    test('fromJson reads every field', () {
      final dto = LoginResponseDto.fromJson(json);

      expect(dto.id, 1);
      expect(dto.username, 'emilys');
      expect(dto.accessToken, 'access-token');
      expect(dto.refreshToken, 'refresh-token');
    });

    test('toEntity maps user fields and leaves tokens out', () {
      final user = LoginResponseDto.fromJson(json).toEntity();

      expect(user.id, 1);
      expect(user.email, 'emily.johnson@x.dummyjson.com');
      expect(user.fullName, 'Emily Johnson');
      expect(user.image, 'https://dummyjson.com/icon/emilys/128');
    });
  });
}
