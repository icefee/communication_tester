part of 'utils.dart';

(int, String?) checkPort(String source) {
  int? port = int.tryParse(source);
  if (port == null) {
    return (0, "非法的端口号, 必须是数字");
  }
  if (port > 65535 || port < 1) {
    return (0, "端口号必须大于1且小于65535");
  }
  return (port, null);
}
