// Local status update API, for Postman or curl.
// Start:  node tools/seed/status_api.js
// Call:   PUT http://localhost:3000/orders/CFC0060300/status   body: {"status":"Delivered"}
// It uses the Firebase service account key, so it only listens on this
// computer (127.0.0.1) and must never be deployed publicly.
const http = require('http');
const { updateOrderStatus } = require('./status_service');

const PORT = process.env.PORT || 3000;

const server = http.createServer(async (req, res) => {
  const send = (code, body) => {
    res.writeHead(code, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(body));
  };

  const match = req.url.match(/^\/orders\/([A-Za-z0-9-]+)\/status$/);
  if (req.method !== 'PUT' || !match) {
    return send(404, { success: false, message: 'Use PUT /orders/{orderNumber}/status' });
  }

  let raw = '';
  for await (const chunk of req) raw += chunk;

  let body;
  try {
    body = JSON.parse(raw || '{}');
  } catch {
    return send(400, { success: false, message: 'Body must be valid JSON' });
  }

  try {
    const data = await updateOrderStatus(match[1], body.status);
    send(200, { success: true, data });
  } catch (e) {
    send(e.statusCode || 500, { success: false, message: e.message });
  }
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`Status API running on http://localhost:${PORT}`);
  console.log('PUT /orders/{orderNumber}/status  {"status": "Delivered"}');
});