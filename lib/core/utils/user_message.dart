import 'package:equatable/equatable.dart';

/// A short message for the user, usually shown as a snackbar.
///
/// Every message gets its own unique id. Without it, the same message twice
/// in a row would look identical, and Bloc would throw the second one away.
class UserMessage extends Equatable {
  UserMessage(this.message, {this.isError = true})
      : id = DateTime.now().microsecondsSinceEpoch;

  final String message;
  final bool isError;
  final int id;

  @override
  List<Object?> get props => [message, isError, id];
}