import 'package:equatable/equatable.dart';

class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    this.requiredPercent = 75,
  });

  final String id;
  final String name;
  final int requiredPercent;

  Subject copyWith({String? name, int? requiredPercent}) {
    return Subject(
      id: id,
      name: name ?? this.name,
      requiredPercent: requiredPercent ?? this.requiredPercent,
    );
  }

  @override
  List<Object?> get props => [id, name, requiredPercent];
}