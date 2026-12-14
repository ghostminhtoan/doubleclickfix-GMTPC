import 'package:flutter_test/flutter_test.dart';
import 'package:double_click_fix_gmtpc/models/mouse_config.dart';

void main() {
  test('MouseConfig default values match specification', () {
    const config = MouseConfig();
    expect(config.leftMs, 60);
    expect(config.rightMs, 60);
    expect(config.middleMs, 50);
  });
}
