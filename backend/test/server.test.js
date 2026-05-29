const assert = require('node:assert/strict');
const { mkdtemp, rm } = require('node:fs/promises');
const { tmpdir } = require('node:os');
const path = require('node:path');
const test = require('node:test');

const { createApp, createStore } = require('../src/server');

async function withServer(fn) {
  const dir = await mkdtemp(path.join(tmpdir(), 'akhdani-backend-'));
  const store = createStore(path.join(dir, 'reimbursements.json'));
  const server = createApp({ store });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();

  try {
    await fn(`http://127.0.0.1:${port}`);
  } finally {
    await new Promise((resolve) => server.close(resolve));
    await rm(dir, { recursive: true, force: true });
  }
}

test('login accepts non-empty username and 4 character password', async () => {
  await withServer(async (baseUrl) => {
    const response = await fetch(`${baseUrl}/api/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username: 'employee', password: '1234' }),
    });
    const body = await response.json();

    assert.equal(response.status, 200);
    assert.equal(body.user.username, 'employee');
    assert.match(body.token, /^demo-token-/);
  });
});

test('reimbursements can be created and listed', async () => {
  await withServer(async (baseUrl) => {
    const reimbursement = {
      id: 'request-1',
      date: '2026-05-29T00:00:00.000Z',
      mealLocation: 'Akhdani Cafeteria',
      totalCost: 45000,
      createdAt: '2026-05-29T05:00:00.000Z',
    };

    const createResponse = await fetch(`${baseUrl}/api/reimbursements`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(reimbursement),
    });
    const createBody = await createResponse.json();

    const listResponse = await fetch(`${baseUrl}/api/reimbursements`);
    const listBody = await listResponse.json();

    assert.equal(createResponse.status, 201);
    assert.equal(createBody.data.id, 'request-1');
    assert.equal(createBody.data.mealLocation, 'Akhdani Cafeteria');
    assert.ok(createBody.data.syncedAt);
    assert.equal(listResponse.status, 200);
    assert.equal(listBody.data.length, 1);
  });
});
