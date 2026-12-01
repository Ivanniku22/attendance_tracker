import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0); // initial state is 0

  @override
  void onChange(Change<int> change) {
    super.onChange(change);
    print(change); // shows currentState → nextState
  }

  void increment() => emit(state + 1);
  void decrement() => emit(state - 1);
  void reset() => emit(0);
}