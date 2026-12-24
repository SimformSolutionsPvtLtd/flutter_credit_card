import 'package:flutter/rendering.dart';
import 'package:flutter_credit_card/src/floating_animation/floating_controller.dart';
import 'package:flutter_credit_card/src/floating_animation/floating_event.dart';
import 'package:flutter_credit_card/src/utils/enumerations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a zero floating event leaves a point unmoved', () {
    final FloatingController controller = FloatingController.predefined();

    final Matrix4 matrix = controller.transform(
      const FloatingEvent(type: FloatingType.pointer),
    );

    expect(
      MatrixUtils.transformPoint(matrix, const Offset(100, 50)),
      const Offset(100, 50),
    );
  });
}
