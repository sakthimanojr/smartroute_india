import 'dart:io';
import 'dart:convert';

void main() {
  var dir = Directory(r'c:\SmartRoute\smartroute_india\lib\screens');
  var files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (var file in files) {
    var content = file.readAsStringSync();
    
    // Add import if not exists
    if (!content.contains("import '../theme/app_theme.dart';")) {
        content = content.replaceFirst("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport '../theme/app_theme.dart';");
    }

    // Replace background colors
    content = content.replaceAll('Color(0xFF0B1020)', 'AppTheme.background');
    content = content.replaceAll('Color(0xFF1A2440)', 'AppTheme.surface');
    content = content.replaceAll('Color(0xFFF5F7FF)', 'AppTheme.softWhite');
    content = content.replaceAll('Color(0xFFA9B4D0)', 'AppTheme.mutedText');
    content = content.replaceAll('Color(0xFF00E5A8)', 'AppTheme.accentGreen');
    content = content.replaceAll('Color(0xFF00C2FF)', 'AppTheme.secondaryCyan');
    content = content.replaceAll('Color(0xFFFF5A7A)', 'AppTheme.errorColor');
    content = content.replaceAll('Color(0x1FFFFFFF)', 'AppTheme.borderGlow');
    content = content.replaceAll('Color(0x61F5F7FF)', 'AppTheme.mutedText.withOpacity(0.5)');
    
    // Attempt to replace ElevatedButton with Container gradient
    // This is hard via simple regex, but let's try a generic approach for standard buttons if they exist
    // Just save the updated colors for now
    
    file.writeAsStringSync(content);
  }
  
  var widgetDir = Directory(r'c:\SmartRoute\smartroute_india\lib\widgets');
  var widgetFiles = widgetDir.listSync().whereType<File>().where((f) => f.path.endsWith('.dart'));
  for (var file in widgetFiles) {
    var content = file.readAsStringSync();
    if (!content.contains("import '../theme/app_theme.dart';")) {
        content = content.replaceFirst("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport '../theme/app_theme.dart';");
    }
    content = content.replaceAll('Color(0xFF0B1020)', 'AppTheme.background');
    content = content.replaceAll('Color(0xFF1A2440)', 'AppTheme.surface');
    content = content.replaceAll('Color(0xFFF5F7FF)', 'AppTheme.softWhite');
    content = content.replaceAll('Color(0xFFA9B4D0)', 'AppTheme.mutedText');
    content = content.replaceAll('Color(0xFF00E5A8)', 'AppTheme.accentGreen');
    content = content.replaceAll('Color(0xFF00C2FF)', 'AppTheme.secondaryCyan');
    content = content.replaceAll('Color(0xFFFF5A7A)', 'AppTheme.errorColor');
    content = content.replaceAll('Color(0x1FFFFFFF)', 'AppTheme.borderGlow');
    file.writeAsStringSync(content);
  }
}
