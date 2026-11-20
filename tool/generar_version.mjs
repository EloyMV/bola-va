import { readFile, writeFile } from 'node:fs/promises';
const pubspec = await readFile(new URL('../pubspec.yaml', import.meta.url), 'utf8');
const version = pubspec.match(/^version:\s*([^+\s]+)\+(\d+)/m);
if (!version) throw new Error('pubspec.yaml debe declarar versión y compilación');
await writeFile(new URL('../lib/ui/core/app_version.dart', import.meta.url),
  `// Generado desde pubspec.yaml mediante tool/generar_version.mjs.\nabstract final class AppVersion {\n  static const nombre = '${version[1]}';\n  static const compilacion = ${version[2]};\n}\n`);
console.log(`Versión ${version[1]} · Compilación ${version[2]}`);
