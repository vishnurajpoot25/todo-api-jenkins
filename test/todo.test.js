const test = require('node:test');
const assert = require('node:assert');
const app = require('../src/app');

let server, url;
test.before(() => { server = app.listen(0); url = `http://127.0.0.1:${server.address().port}`; });
test.after(() => server.close());

test('health ok', async () => {
  const r = await fetch(`${url}/health`);
  assert.strictEqual(r.status, 200);
});

test('todo add hota hai', async () => {
  const r = await fetch(`${url}/todos`, {
    method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ title: 'Jenkins seekho' }),
  });
  assert.strictEqual(r.status, 201);
});

test('title ke bina 400', async () => {
  const r = await fetch(`${url}/todos`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: '{}' });
  assert.strictEqual(r.status, 400);
});
