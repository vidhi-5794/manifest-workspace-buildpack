const assert = require('node:assert/strict');
const { execFileSync, spawnSync } = require('node:child_process');
const { existsSync } = require('node:fs');
const test = require('node:test');

const kitJq = '/opt/cnb-tools/bin/jq';
const jq = existsSync(kitJq) ? kitJq : 'jq';

test('the locked Node.js and jq toolchain works', () => {
  assert.equal(process.version, 'v24.23.0');
  assert.equal(execFileSync(jq, ['--version'], { encoding: 'utf8' }).trim(), 'jq-1.8.2');
  const result = execFileSync(jq, ['-er', '.workspace'], {
    encoding: 'utf8',
    input: '{"workspace":"ready"}',
  });
  assert.equal(result.trim(), 'ready');
});

test('a pending optional task does not block the release', () => {
  const result = spawnSync(jq, ['-r', '-f', 'release-gate.jq', 'release-checklist.json'], {
    cwd: __dirname,
    encoding: 'utf8',
  });
  assert.equal(result.status, 0);
  assert.equal(result.stdout.trim(), 'Release ready');
});

test('the gate reports all pending and failed required checks', () => {
  const result = spawnSync(jq, ['-r', '-f', 'release-gate.jq', 'release-checklist-blocked.json'], {
    cwd: __dirname,
    encoding: 'utf8',
  });
  assert.equal(result.status, 1);
  assert.match(result.stderr, /Artifact checksum: pending/);
  assert.match(result.stderr, /Staging smoke test: failed/);
  assert.doesNotMatch(result.stderr, /Publish release notes/);
});

test('the gate rejects an empty checklist', () => {
  const result = spawnSync(jq, ['-r', '-f', 'release-gate.jq'], {
    cwd: __dirname,
    encoding: 'utf8',
    input: '{"checks":[]}',
  });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /must have at least one required check/);
});
