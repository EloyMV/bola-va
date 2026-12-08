import { createHash } from 'node:crypto';
import { promises as fs } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const publicRoot = path.join(root, 'publicacion', 'public');

function isWithin(parent, target) {
  const relative = path.relative(parent, target);
  return relative !== '' && relative !== '..' && !relative.startsWith(`..${path.sep}`) && !path.isAbsolute(relative);
}

async function pathExists(target) {
  try {
    return await fs.lstat(target);
  } catch (error) {
    if (error.code === 'ENOENT') return null;
    throw error;
  }
}

async function main() {
  const release = JSON.parse(await fs.readFile(path.join(publicRoot, 'release.json'), 'utf8'));
  const repository = process.env.GITHUB_REPOSITORY || 'EloyMV/bola-va';
  if (!/^[A-Za-z0-9][A-Za-z0-9._-]*\/[A-Za-z0-9][A-Za-z0-9._-]*$/.test(repository)) {
    throw new Error('GITHUB_REPOSITORY debe tener el formato propietario/repositorio.');
  }
  if (!/^\d+\.\d+\.\d+$/.test(release.version)) {
    throw new Error('release.json debe declarar una versión x.y.z.');
  }
  const apk = release.apk;
  const fileName = `bola-va-release-${release.version}.apk`;
  const relativePath = path.posix.join('apk', fileName);
  if (apk?.fileName !== fileName || apk?.path !== relativePath) {
    throw new Error(`El APK debe usar el nombre ${fileName} y la ruta relativa ${relativePath}.`);
  }
  if (!Number.isSafeInteger(apk.sizeBytes) || apk.sizeBytes <= 0 || !/^[a-f0-9]{64}$/.test(apk.sha256)) {
    throw new Error('release.json debe declarar el tamaño y el SHA-256 válidos del APK.');
  }

  const directory = path.join(publicRoot, 'apk');
  const destination = path.join(publicRoot, ...relativePath.split('/'));
  if (!isWithin(publicRoot, directory) || !isWithin(directory, destination)) {
    throw new Error('El destino del APK debe permanecer dentro de publicacion/public/apk.');
  }
  const publicDetails = await fs.lstat(publicRoot);
  const existingDirectory = await pathExists(directory);
  if (!publicDetails.isDirectory() || publicDetails.isSymbolicLink() || existingDirectory?.isSymbolicLink() || (existingDirectory && !existingDirectory.isDirectory())) {
    throw new Error('El destino de publicación debe ser una carpeta regular, sin enlaces simbólicos.');
  }
  const previousOutput = await pathExists(destination);
  if (previousOutput && (!previousOutput.isFile() || previousOutput.isSymbolicLink())) {
    throw new Error('El destino del APK debe ser un archivo regular, sin enlaces simbólicos.');
  }

  const url = `https://github.com/${repository}/releases/download/v${release.version}/${encodeURIComponent(fileName)}`;
  console.log(`Descargando Android desde la Release v${release.version} de ${repository}.`);
  const response = await fetch(url, {
    headers: { Accept: 'application/octet-stream', 'User-Agent': 'BolaVa-Pages' },
    signal: AbortSignal.timeout(120000),
  });
  if (!response.ok || !response.body) {
    throw new Error(`El APK de la Release no está disponible (HTTP ${response.status}).`);
  }
  const contentLength = response.headers.get('content-length');
  if (contentLength !== null && Number(contentLength) !== apk.sizeBytes) {
    await response.body.cancel();
    throw new Error('El tamaño anunciado por la Release no coincide con release.json.');
  }

  const chunks = [];
  const hash = createHash('sha256');
  let downloadedBytes = 0;
  for await (const chunk of response.body) {
    downloadedBytes += chunk.byteLength;
    if (downloadedBytes > apk.sizeBytes) {
      throw new Error('El APK descargado supera el tamaño declarado en release.json.');
    }
    hash.update(chunk);
    chunks.push(chunk);
  }
  if (downloadedBytes !== apk.sizeBytes || hash.digest('hex') !== apk.sha256) {
    throw new Error('El tamaño o el SHA-256 del APK descargado no coincide con release.json. No se publica.');
  }

  await fs.mkdir(directory, { recursive: true });
  const temporary = `${destination}.tmp-${process.pid}`;
  try {
    await fs.writeFile(temporary, Buffer.concat(chunks, downloadedBytes), { flag: 'wx' });
    await fs.rename(temporary, destination);
  } finally {
    await fs.rm(temporary, { force: true });
  }
  console.log(`APK verificado: ${relativePath}; ${downloadedBytes} bytes; SHA-256 ${apk.sha256}.`);
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
