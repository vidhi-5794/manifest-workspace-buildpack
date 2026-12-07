const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const test = require('node:test');

test('the locked Node.js and jq toolchain works inside the sandbox', () => {
  assert.equal(process.version, 'v24.23.0');
  const jq = '/opt/cnb-tools/bin/jq';
  assert.equal(execFileSync(jq, ['--version'], { encoding: 'utf8' }).trim(), 'jq-1.8.2');
  const result = execFileSync(jq, ['-er', '.workspace'], {
    encoding: 'utf8',
    input: '{"workspace":"ready"}',
  });
  assert.equal(result.trim(), 'ready');
});
