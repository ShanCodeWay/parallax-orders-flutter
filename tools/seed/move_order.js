// Moves an order's vehicle to a point on its route (for demos and testing).
// Usage: node tools/seed/move_order.js <orderNumber> <waypointIndex 0-7>
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function main() {
  const [orderNumber, indexArg] = process.argv.slice(2);
  if (!orderNumber || indexArg === undefined) {
    console.log('Usage: node tools/seed/move_order.js <orderNumber> <waypointIndex>');
    process.exit(1);
  }

  const ref = db.collection('orders').doc(orderNumber);
  const snap = await ref.get();
  if (!snap.exists) throw new Error(`Order ${orderNumber} not found`);

  const waypoints = snap.data().tracking.waypoints;
  const index = Number(indexArg);
  if (!Number.isInteger(index) || index < 0 || index >= waypoints.length) {
    throw new Error(`Index must be between 0 and ${waypoints.length - 1}`);
  }

  await ref.update({
    'tracking.current': {
      lat: waypoints[index].lat,
      lng: waypoints[index].lng,
      updatedAt: Timestamp.now(),
    },
    updatedAt: Timestamp.now(),
  });
  console.log(`Moved ${orderNumber} to waypoint ${index}`);
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});