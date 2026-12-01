import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    this.attended = 0,
    this.total = 0,
  });

  final String id;
  final String name;
  final int attended;
  final int total;

  double get percentage => total == 0 ? 0 : attended / total * 100;

  Subject copyWith({String? name, int? attended, int? total}) {
    return Subject(
      id: id,
      name: name ?? this.name,
      attended: attended ?? this.attended,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [id, name, attended, total];
}