// Updates an order's status in Firestore and sends a push notification.
// Used by update_status.js (command line) and status_api.js (HTTP API).
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

// Every logged-in device is subscribed to this topic by the app.
const TOPIC = 'order-updates';

// How far along the route each status puts the vehicle (waypoint index).
const PROGRESS = {
  'Draft': 0,
  'Confirmed': 0,
  'Cancelled': 2,
  'Delivered': 7,
  'Partially Delivered': 6,
  'Rescheduled': 4,
  'Failed To Deliver': 5,
};
const STATUSES = Object.keys(PROGRESS);

class HttpError extends Error {
  constructor(statusCode, message) {
    super(message);
    this.statusCode = statusCode;
  }
}

async function updateOrderStatus(orderNumber, newStatus, { push = false } = {}) {
  if (!STATUSES.includes(newStatus)) {
    throw new HttpError(400, `Status must be one of: ${STATUSES.join(', ')}`);
  }

  const ref = db.collection('orders').doc(orderNumber);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpError(404, `Order ${orderNumber} not found`);

  const order = snap.data();
  if (order.status === newStatus) {
    throw new HttpError(409, `Order ${orderNumber} is already ${newStatus}`);
  }

  // Newest history entry first, as the app shows it.
  const history = [
    {
      status: newStatus,
      description: `Status updated to ${newStatus}`,
      userName: 'Demo Admin',
      userRole: 'Super Admin',
    },
    ...(order.history || []),
  ];

  // Move the vehicle so the tracking map reflects the new status.
  const waypoints = order.tracking.waypoints;
  const point = waypoints[Math.min(PROGRESS[newStatus], waypoints.length - 1)];

  await ref.update({
    status: newStatus,
    history,
    updatedAt: Timestamp.now(),
    'tracking.current': { lat: point.lat, lng: point.lng, updatedAt: Timestamp.now() },
  });

  const result = { orderNumber, previousStatus: order.status, status: newStatus };

  if (push) {
    try {
      result.messageId = await getMessaging().send({
        topic: TOPIC,
        notification: {
          title: `Order ${orderNumber} updated`,
          body: `Status changed to ${newStatus}`,
        },
        data: { orderNumber, status: newStatus },
        android: { priority: 'high' },
      });
    } catch (e) {
      // The order is already updated; report that the push failed.
      result.pushError = e.message;
    }
  }
  return result;
}

module.exports = { updateOrderStatus, STATUSES, HttpError };