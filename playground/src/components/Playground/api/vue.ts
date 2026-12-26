import ts from 'typescript'
import { parse } from 'vue/compiler-sfc'
import { defaults, row, toast, type Row } from './model'

export function vue(source: string, name: string) {
  const { scriptSetup, template } = parse(source).descriptor
  const file = ts.createSourceFile('setup.ts', scriptSetup?.content ?? '', ts.ScriptTarget.Latest, true)
  const rows: Row[] = []
  function visit(call: ts.CallExpression, binding?: ts.BindingName) {
    const macro = call.expression.getText()
    const type = call.typeArguments?.[0]
    if (!type) return
    if (macro === 'defineModel') {
      const name = call.arguments.find(ts.isStringLiteral)?.text ?? 'modelValue'
      const options = call.arguments.find(ts.isObjectLiteralExpression)?.properties.filter(ts.isPropertyAssignment)
      const initial = options?.find(p => p.name.getText() === 'default')?.initializer.getText().replace(/^\(\) => /, '')
        .replace(/^.*=> props\.precision === 'second' \? (.+) : (.+)$/, 'auto / minute → $2, second → $1')
      rows.push(row(name, type.getText(), initial, options?.some(p => p.name.getText() === 'required' && p.initializer.kind === ts.SyntaxKind.TrueKeyword)),
        { name: 'update:' + name, type: '[value: ' + type.getText() + ']', kind: 'events' })
    } else if ((macro === 'defineProps' || macro === 'defineEmits') && ts.isTypeLiteralNode(type)) {
      const values = binding ? defaults(binding) : new Map<string, string>()
      for (const p of type.members) {
        if (!ts.isPropertySignature(p) || !p.type) continue
        const name = p.name.getText().replace(/['"]/g, '')
        const text = p.type.getText()
        if (macro === 'defineEmits') rows.push({ name, type: text, kind: 'events' })
        else rows.push(row(name, text, values.get(name) || (p.questionToken && text === 'boolean' ? 'false' : undefined), !p.questionToken))
      }
    }
  }
  for (const statement of file.statements) {
    if (ts.isExpressionStatement(statement) && ts.isCallExpression(statement.expression)) visit(statement.expression)
    if (ts.isVariableStatement(statement)) for (const declaration of statement.declarationList.declarations) {
      if (declaration.initializer && ts.isCallExpression(declaration.initializer)) visit(declaration.initializer, declaration.name)
    }
  }
  function slots(nodes: NonNullable<NonNullable<typeof template>['ast']>['children']) {
    for (const node of nodes) {
      if (!('tag' in node)) continue
      if (node.tag === 'slot') {
        const attr = node.props.find(p => p.name === 'name')
        const key = attr && 'value' in attr ? attr.value?.content ?? 'default' : 'default'
        const scope = node.props.flatMap(p => p.name === 'bind' && 'arg' in p && p.arg && 'content' in p.arg ? [p.arg.content] : [])
        if (!rows.some(r => r.kind === 'slots' && r.name === key)) rows.push({ name: key, type: scope.length ? '{ ' + scope.join(', ') + ' }' : '—', kind: 'slots' })
      }
      slots(node.children)
    }
  }
  slots(template?.ast?.children ?? [])
  if (name === 'Toast') rows.push(...toast())
  return rows
}
