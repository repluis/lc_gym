import '../entities/log.dart';

abstract class LogRepository {
  Future<String> create(Log log);
  Future<List<Log>> getAll();
  Future<List<Log>> getByType(String type);
  Future<List<Log>> getByUserName(String userName);
}

