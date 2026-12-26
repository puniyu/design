import { locale } from '@/locale'
import type { Values } from './definePlayground'

export function dartString(value: string) {
  return `'${JSON.stringify(value).slice(1, -1).replace(/['$]/g, '\\$&')}'`
}

function parseToken(value: string): unknown {
  if (value === 'undefined') return null
  try {
    return JSON.parse(value)
  } catch {
    return value
  }
}

export function flutterTokens(bindings: Values, values: Values, label: string, custom: Record<string, string> = {}) {
  const tokens: Record<string, string> = { ...custom }
  for (const [key, value] of Object.entries(bindings)) tokens[key] = String(value ?? null)
  tokens.text = dartString(label)
  const parsed = Object.fromEntries(Object.entries(custom).map(([key, value]) => [key, parseToken(value)]))
  for (const [key, value] of Object.entries({ ...parsed, ...bindings, ...values })) {
    tokens['dart:' + key] = typeof value === 'string' ? dartString(value) : JSON.stringify(value ?? null).replace(/\$/g, '\\$&')
    tokens['enum:' + key] = String(value ?? null).replace(/^./, c => c.toLowerCase()).replace(/[-_\s]+(\w)/g, (_, c: string) => c.toUpperCase())
  }
  return tokens
}

export function flutterSnippets(source: string) {
  const parts = source.trim().split(/^[ \t]*\/\/ ---[ \t]*\r?$/m)
  const expression = parts.pop()!.trim()
  const declarations = parts.join('\n').trim()
  const example = parts.length ? `class Example extends StatefulWidget {
  const Example({super.key});

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
${declarations.replace(/^/gm, '  ')}

  @override
  Widget build(BuildContext context) {
    return ${expression.replaceAll('\n', '\n    ')};
  }
}` : expression
  const widget = /\bcontext\b/.test(expression) ? `Builder(
  builder: (context) => ${expression.replaceAll('\n', '\n  ')},
)` : expression
  const child = parts.length ? 'const Example()' : widget.replaceAll('\n', '\n        ')
  const asyncImport = /\b(?:Timer|Completer|StreamController|StreamSubscription|unawaited)\b/.test(source) ? "import 'dart:async';\n\n" : ''
  const [language, region] = locale.value.split('-')
  const full = `${asyncImport}import 'package:material_ui/material_ui.dart';
import 'package:puniyu_design/puniyu_design.dart';

void main() {
  runApp(MaterialApp(
    locale: const Locale('${language}', '${region}'),
    supportedLocales: PuniyuLocalizations.supportedLocales,
    localizationsDelegates: const [
      PuniyuLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    darkTheme: ThemeData.dark(),
    home: Scaffold(
      body: Center(
        child: ${child},
      ),
    ),
  ));
}${parts.length ? '\n\n' + example : ''}`
  const image = example.includes('PAvatar(') ? 'avatar' : 'landscape'
  const short = example.replace(/data:image\/png;base64,[A-Za-z0-9+/]+=*/g, `https://example.com/${image}.png`)
  return { short, full }
}
