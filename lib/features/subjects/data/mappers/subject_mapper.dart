import '../../../../core/database/app_database.dart';
import '../../domain/entities/subject.dart';

extension SubjectRowMapper on SubjectRow {
  Subject toEntity() {
    return Subject(
      id: id,
      name: name,
      requiredPercent: requiredPercent,
    );
  }
}

extension SubjectMapper on Subject {
  SubjectsTableCompanion toCompanion() {
    return SubjectsTableCompanion.insert(
      id: id,
      name: name,
      requiredPercent: requiredPercent,
    );
  }
}