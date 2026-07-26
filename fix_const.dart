import 'dart:io';

void main() {
  var dir = Directory(r'c:\SmartRoute\smartroute_india\lib\screens');
  var files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (var file in files) {
    var content = file.readAsStringSync();
    content = content.replaceAll('const AppTheme', 'AppTheme');
    // also we need to fix const BoxConstraints or const BoxDecoration that contain AppTheme.xxx if the variables are not const. But AppTheme variables are const.
    file.writeAsStringSync(content);
  }
  
  var widgetDir = Directory(r'c:\SmartRoute\smartroute_india\lib\widgets');
  var widgetFiles = widgetDir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  for (var file in widgetFiles) {
    var content = file.readAsStringSync();
    content = content.replaceAll('const AppTheme', 'AppTheme');
    file.writeAsStringSync(content);
  }
}
