/// All DummyJSON URLs in one place, so a change happens in one file.
///
/// `abstract final`: the class can't be created or extended. It only
/// groups constants together.
abstract final class ApiEndpoints {
  static const baseUrl = 'https://dummyjson.com';

  //Auth
  static const login = '/auth/login';
  static const me = '/auth/me';
}
