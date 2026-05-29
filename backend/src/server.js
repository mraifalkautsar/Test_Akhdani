const { createServer } = require('node:http');
const { mkdir, readFile, writeFile } = require('node:fs/promises');
const path = require('node:path');

const defaultPort = Number(process.env.PORT || 3000);
const defaultDataFile =
  process.env.DATA_FILE || path.join(__dirname, '..', 'data', 'reimbursements.json');

function jsonResponse(res, statusCode, body) {
  const payload = JSON.stringify(body);
  res.writeHead(statusCode, {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(payload),
  });
  res.end(payload);
}

function emptyResponse(res, statusCode) {
  res.writeHead(statusCode, {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  });
  res.end();
}

async function parseJsonBody(req) {
  const chunks = [];
  for await (const chunk of req) {
    chunks.push(chunk);
  }

  if (chunks.length === 0) {
    return {};
  }

  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    const error = new Error('Request body must be valid JSON.');
    error.statusCode = 400;
    throw error;
  }
}

function validateLogin(body) {
  const username = String(body.username || '').trim();
  const password = String(body.password || '');

  if (!username || password.length < 4) {
    const error = new Error('Username is required and password must be at least 4 characters.');
    error.statusCode = 401;
    throw error;
  }

  return { username };
}

function validateReimbursement(body) {
  const id = String(body.id || '').trim();
  const mealLocation = String(body.mealLocation || '').trim();
  const totalCost = Number(body.totalCost);
  const date = new Date(body.date);
  const createdAt = new Date(body.createdAt || Date.now());

  if (!id) {
    const error = new Error('id is required.');
    error.statusCode = 400;
    throw error;
  }

  if (Number.isNaN(date.getTime())) {
    const error = new Error('date must be a valid ISO date.');
    error.statusCode = 400;
    throw error;
  }

  if (!mealLocation) {
    const error = new Error('mealLocation is required.');
    error.statusCode = 400;
    throw error;
  }

  if (!Number.isFinite(totalCost) || totalCost <= 0) {
    const error = new Error('totalCost must be greater than zero.');
    error.statusCode = 400;
    throw error;
  }

  return {
    id,
    date: date.toISOString(),
    mealLocation,
    totalCost,
    createdAt: createdAt.toISOString(),
    syncedAt: new Date().toISOString(),
  };
}

function createStore(dataFile = defaultDataFile) {
  async function readAll() {
    try {
      const raw = await readFile(dataFile, 'utf8');
      return JSON.parse(raw);
    } catch (error) {
      if (error.code === 'ENOENT') {
        return [];
      }
      throw error;
    }
  }

  async function writeAll(items) {
    await mkdir(path.dirname(dataFile), { recursive: true });
    await writeFile(dataFile, JSON.stringify(items, null, 2));
  }

  async function upsert(item) {
    const items = await readAll();
    const index = items.findIndex((existing) => existing.id === item.id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.push(item);
    }
    await writeAll(items);
    return item;
  }

  return { readAll, upsert };
}

function createApp({ store = createStore() } = {}) {
  return createServer(async (req, res) => {
    try {
      const url = new URL(req.url, 'http://localhost');

      if (req.method === 'OPTIONS') {
        emptyResponse(res, 204);
        return;
      }

      if (req.method === 'GET' && url.pathname === '/health') {
        jsonResponse(res, 200, { status: 'ok' });
        return;
      }

      if (req.method === 'POST' && url.pathname === '/api/login') {
        const body = await parseJsonBody(req);
        const user = validateLogin(body);
        jsonResponse(res, 200, {
          token: `demo-token-${Date.now()}`,
          user,
        });
        return;
      }

      if (req.method === 'GET' && url.pathname === '/api/reimbursements') {
        const items = await store.readAll();
        jsonResponse(res, 200, { data: items });
        return;
      }

      if (req.method === 'POST' && url.pathname === '/api/reimbursements') {
        const body = await parseJsonBody(req);
        const reimbursement = validateReimbursement(body);
        const saved = await store.upsert(reimbursement);
        jsonResponse(res, 201, { data: saved });
        return;
      }

      jsonResponse(res, 404, { message: 'Route not found.' });
    } catch (error) {
      jsonResponse(res, error.statusCode || 500, {
        message: error.message || 'Internal server error.',
      });
    }
  });
}

if (require.main === module) {
  const server = createApp();
  server.listen(defaultPort, '0.0.0.0', () => {
    console.log(`Akhdani reimbursement backend listening on port ${defaultPort}`);
  });
}

module.exports = { createApp, createStore };
