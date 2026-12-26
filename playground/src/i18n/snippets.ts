import ts from 'typescript'
import { MagicString, type SFCBlock, type SFCDescriptor } from 'vue/compiler-sfc'

type Target = { start: number, end: number, attribute?: string }
type Visitor = (file: ts.SourceFile, offset: number, target?: Target, singleQuoted?: boolean) => void

export function visitExpressions(template: SFCDescriptor['template'], visit: Visitor) {
  if (!template?.ast) return
  const { content } = template
  const start = template.loc.start.offset
  const children = template.ast.children
  function expression(loc: SFCBlock['loc'], outer?: SFCBlock['loc'], attribute?: string) {
    const file = ts.createSourceFile('expression.ts', loc.source, ts.ScriptTarget.Latest, true)
    const offset = loc.start.offset - start
    const target = outer && { start: outer.start.offset - start, end: outer.end.offset - start, attribute }
    visit(file, offset, target, content[offset - 1] === "'")
  }
  function walk(nodes: typeof children) {
    for (const node of nodes) {
      if ('props' in node) {
        for (const prop of node.props) {
          if (!('exp' in prop) || !prop.exp) continue
          const attribute = prop.name === 'bind' && !prop.modifiers.length && prop.arg && 'isStatic' in prop.arg && prop.arg.isStatic
            ? prop.arg.content : undefined
          expression(prop.exp.loc, attribute ? prop.loc : undefined, attribute)
        }
        walk(node.children)
      } else if ('content' in node && typeof node.content === 'object') {
        expression(node.content.loc, node.loc)
      }
    }
  }
  walk(children)
}

export function extractSource({ scriptSetup, template, styles }: SFCDescriptor) {
  if (!template?.ast) throw new Error('Missing example template')
  const bindings = new Set<string>()
  const setup = new MagicString(scriptSetup?.content ?? '')
  const markup = new MagicString(template.content)
  const script = ts.createSourceFile('setup.ts', setup.original, ts.ScriptTarget.Latest, true)
  for (const statement of script.statements) {
    if (!ts.isImportDeclaration(statement) || !ts.isStringLiteral(statement.moduleSpecifier) || statement.moduleSpecifier.text !== '@/locale') continue
    const imports = statement.importClause?.namedBindings
    if (!imports || !ts.isNamedImports(imports)) continue
    for (const item of imports.elements) {
      const name = (item.propertyName ?? item.name).text
      if (name !== 'demo' && name !== 'demoId') throw new Error(`Unsupported snippet import ${name}`)
      bindings.add(item.name.text)
    }
    setup.remove(statement.getStart(), statement.end)
  }

  function transform(file: ts.SourceFile, output: MagicString, offset: number, target?: Target, singleQuoted = false) {
    function visit(node: ts.Node) {
      if (ts.isCallExpression(node) && ts.isIdentifier(node.expression) && bindings.has(node.expression.text)) {
        const [arg] = node.arguments
        if (node.arguments.length !== 1 || !(ts.isStringLiteralLike(arg) || ts.isIdentifier(arg))) {
          throw new Error(`Expected a demo key or identifier in ${node.getText()}`)
        }
        if (target && ts.isStringLiteralLike(arg) && file.statements.length === 1 && ts.isExpressionStatement(node.parent) && node.parent.parent === file) {
          const marker = `\0markup:${arg.text}\0`
          output.overwrite(target.start, target.end, target.attribute ? `${target.attribute}="${marker}"` : marker)
          return
        }
        const value = ts.isIdentifier(arg) ? arg.text : `\0${singleQuoted ? 'single' : 'literal'}:${arg.text}\0`
        output.overwrite(offset + node.getStart(), offset + node.end, value)
        return
      }
      ts.forEachChild(node, visit)
    }
    visit(file)
  }
  transform(script, setup, 0)
  visitExpressions(template, (file, offset, target, single) => transform(file, markup, offset, target, single))
  const example = markup.toString().replace(/^  /gm, '').trim()
  const source = [
    scriptSetup && `<script setup lang="ts">\n${setup.toString().trim()}\n</script>`,
    `<template>${markup}</template>`,
    ...styles.map(style => `<style${style.scoped ? ' scoped' : ''}>${style.content}</style>`),
  ].filter(Boolean).join('\n\n')
  return { example, source }
}
