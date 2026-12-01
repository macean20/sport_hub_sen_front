class ApiConstants {
  // Mets true pour le serveur de prod, false pour le local
  static const bool useProduction = true;

  static const String _prodUrl = 'http://49.12.13.203:8080';
  // static const String _prodUrl = 'https://api.sporthubsn.com';

  static const String _localUrl = 'http://localhost:8080';

  // si t'as un simulator android decommante ceci et commente ce qui est en haut
  // static const String _localUrl = 'http://10.0.2.2:8080';

  static const String baseUrl = useProduction ? _prodUrl : _localUrl;
}
