import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter_test/flutter_test.dart';

Finder findDrawing(StateArt art) => find.byWidgetPredicate(
  (widget) => widget is StateDrawing && widget.art == art,
);
