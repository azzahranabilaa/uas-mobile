import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

/// Widget yang otomatis translate text berdasarkan bahasa yang dipilih
class TranslatedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TranslatedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return FutureBuilder<String>(
      future: languageProvider.translate(text),
      initialData: text, // Show original text while loading
      builder: (context, snapshot) {
        return Text(
          snapshot.data ?? text,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// Extension untuk mudahkan penggunaan
extension TranslateExtension on String {
  // Translate async
  Future<String> tr(BuildContext context) async {
    final provider = Provider.of<LanguageProvider>(context, listen: false);
    return await provider.translate(this);
  }
  
  // Get TranslatedText widget
  Widget translated({
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return TranslatedText(
      this,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}