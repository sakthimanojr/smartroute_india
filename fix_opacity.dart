import 'dart:io';

void main() {
  var dir = Directory(r'c:\SmartRoute\smartroute_india\lib\screens');
  var files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (var file in files) {
    var content = file.readAsStringSync();
    
    content = content.replaceAll('AppTheme.mutedText.withOpacity(0.5)', 'AppTheme.mutedTextDark');
    content = content.replaceAll('AppTheme.accentGreen.withValues(alpha: 0.2)', 'AppTheme.accentGreenLight');
    content = content.replaceAll('AppTheme.errorColor.withValues(alpha: 0.1)', 'AppTheme.errorColorLight');

    file.writeAsStringSync(content);
  }
  
  var widgetDir = Directory(r'c:\SmartRoute\smartroute_india\lib\widgets');
  var widgetFiles = widgetDir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  for (var file in widgetFiles) {
    var content = file.readAsStringSync();
    content = content.replaceAll('AppTheme.mutedText.withOpacity(0.5)', 'AppTheme.mutedTextDark');
    content = content.replaceAll('AppTheme.accentGreen.withValues(alpha: 0.2)', 'AppTheme.accentGreenLight');
    content = content.replaceAll('AppTheme.errorColor.withValues(alpha: 0.1)', 'AppTheme.errorColorLight');
    file.writeAsStringSync(content);
  }
}
