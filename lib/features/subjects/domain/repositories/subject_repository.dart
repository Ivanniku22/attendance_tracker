import '../entities/subject.dart';

abstract class SubjectRepository {
  Stream<List<Subject>> watchSubjects();
  Future<void> addSubject(Subject subject);
  Future<void> updateSubject(Subject subject);
  Future<void> deleteSubject(String id);
}