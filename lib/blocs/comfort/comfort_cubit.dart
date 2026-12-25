import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How large the app's text is, on top of the phone's own setting.
enum TextSize {
  normal(1),
  large(1.15),
  veryLarge(1.3);

  final double factor;

  const TextSize(this.factor);
}

class Comfort extends Equatable {
  final TextSize textSize;
  final bool hasHighContrast;
  final bool hasLessMovement;
  final bool flashesWithTimer;

  const Comfort({
    this.textSize = TextSize.normal,
    this.hasHighContrast = false,
    this.hasLessMovement = false,
    this.flashesWithTimer = false,
  });

  Comfort copyWith({
    TextSize? textSize,
    bool? hasHighContrast,
    bool? hasLessMovement,
    bool? flashesWithTimer,
  }) => Comfort(
    textSize: textSize ?? this.textSize,
    hasHighContrast: hasHighContrast ?? this.hasHighContrast,
    hasLessMovement: hasLessMovement ?? this.hasLessMovement,
    flashesWithTimer: flashesWithTimer ?? this.flashesWithTimer,
  );

  @override
  List<Object?> get props => [
    textSize,
    hasHighContrast,
    hasLessMovement,
    flashesWithTimer,
  ];
}

/// The "make it yours" choices, kept on the device.
class ComfortCubit extends Cubit<Comfort> {
  ComfortCubit([super.saved = const Comfort()]);

  static Future<Comfort> load() async {
    final preferences = await SharedPreferences.getInstance();
    return Comfort(
      textSize: TextSize.values[preferences.getInt('comfortTextSize') ?? 0],
      hasHighContrast: preferences.getBool('comfortContrast') ?? false,
      hasLessMovement: preferences.getBool('comfortStill') ?? false,
      flashesWithTimer: preferences.getBool('comfortFlash') ?? false,
    );
  }

  void change(Comfort comfort) {
    emit(comfort);
    unawaited(_save(comfort));
  }

  Future<void> _save(Comfort comfort) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('comfortTextSize', comfort.textSize.index);
    await preferences.setBool('comfortContrast', comfort.hasHighContrast);
    await preferences.setBool('comfortStill', comfort.hasLessMovement);
    await preferences.setBool('comfortFlash', comfort.flashesWithTimer);
  }
}
