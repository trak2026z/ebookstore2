import { execFileSync } from 'node:child_process';
import { readdir, readFile } from 'node:fs/promises';
import { join, relative } from 'node:path';
import process from 'node:process';

const repositoryRoot = process.cwd();
const errors = [];
const ignoredDirectories = new Set(['.git', 'coverage', 'dist', 'node_modules']);
const forbiddenLockfiles = new Set(['bun.lock', 'bun.lockb', 'pnpm-lock.yaml', 'yarn.lock']);
const requiredScripts = [
  'build',
  'format:check',
  'lint',
  'quality',
  'test',
  'test:ci',
  'typecheck',
  'validate:repo',
];
const expectedWorkspaces = ['apps/*', 'packages/*'];

async function collectFiles(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const collectedFiles = [];

  for (const entry of entries) {
    if (entry.isDirectory() && ignoredDirectories.has(entry.name)) {
      continue;
    }

    const absolutePath = join(directory, entry.name);

    if (entry.isDirectory()) {
      collectedFiles.push(...(await collectFiles(absolutePath)));
      continue;
    }

    if (entry.isFile()) {
      collectedFiles.push(relative(repositoryRoot, absolutePath));
    }
  }

  return collectedFiles;
}

function collectTrackedFiles(pathspecs) {
  const output = execFileSync('git', ['ls-files', '-z', '--', ...pathspecs], {
    cwd: repositoryRoot,
    encoding: 'utf8',
  });

  return output.split('\0').filter(Boolean);
}

function assert(condition, message) {
  if (!condition) {
    errors.push(message);
  }
}

const nodeMajorVersion = Number.parseInt(process.versions.node.split('.')[0] ?? '', 10);
assert(
  Number.isInteger(nodeMajorVersion) && nodeMajorVersion >= 24 && nodeMajorVersion < 27,
  `Node.js 24-26 is required; detected ${process.versions.node}.`,
);

const packageJson = JSON.parse(await readFile(join(repositoryRoot, 'package.json'), 'utf8'));
assert(packageJson.private === true, 'The root package must be private.');

const workspaces = Array.isArray(packageJson.workspaces) ? packageJson.workspaces : [];
assert(
  JSON.stringify(workspaces) === JSON.stringify(expectedWorkspaces),
  `Workspaces must be exactly: ${expectedWorkspaces.join(', ')}.`,
);

for (const requiredScript of requiredScripts) {
  assert(
    typeof packageJson.scripts?.[requiredScript] === 'string',
    `Missing root script: ${requiredScript}.`,
  );
}

const repositoryFiles = await collectFiles(repositoryRoot);
const lockfiles = repositoryFiles.filter(
  (filePath) =>
    filePath === 'package-lock.json' || forbiddenLockfiles.has(filePath.split('/').at(-1)),
);

assert(
  lockfiles.length === 1 && lockfiles[0] === 'package-lock.json',
  `Exactly one root package-lock.json is required; found: ${lockfiles.join(', ') || 'none'}.`,
);

const trackedMacOsArtifacts = collectTrackedFiles(['.DS_Store', ':(glob)**/.DS_Store']);
assert(
  trackedMacOsArtifacts.length === 0,
  `Remove tracked macOS artifacts from Git: ${trackedMacOsArtifacts.join(', ')}.`,
);

if (errors.length > 0) {
  console.error('Repository validation failed:');
  for (const error of errors) {
    console.error(`- ${error}`);
  }
  process.exitCode = 1;
} else {
  console.log('Repository validation passed.');
}
