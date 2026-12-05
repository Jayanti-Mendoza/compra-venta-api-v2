class Env {
  /*
    Para emulador Android:
    http://10.0.2.2:8000/api/v1

    Para celular físico:
    http://IP_DE_TU_PC:8000/api/v1

    Para Flutter Web o escritorio:
    http://127.0.0.1:8000/api/v1
  */
  static const String apiBaseUrl = 'http://10.64.135.134:8000/api/v1';

  static const String storageTokenKey = 'auth_token';
  static const String storageUserKey = 'auth_user';
}
