// Seeds Firestore with demo orders (same data as the Postman mock).
// Run once from the project root: node tools/seed/seed_orders.js
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

const ORDER_COUNT = 14;
const statuses = [
  'Confirmed', 'Cancelled', 'Delivered', 'Draft',
  'Partially Delivered', 'Rescheduled', 'Failed To Deliver',
];

// Approximate route Nugegoda -> Colombo 01 as [lat, lng]
const route = [
  [6.8649, 79.8997], [6.8736, 79.8905], [6.8832, 79.8780], [6.8883, 79.8650],
  [6.8944, 79.8550], [6.9109, 79.8483], [6.9271, 79.8450], [6.9344, 79.8428],
];

// How far along the route each status is
const progressByStatus = {
  'Draft': 0, 'Confirmed': 0, 'Cancelled': 2, 'Delivered': 7,
  'Partially Delivered': 6, 'Rescheduled': 4, 'Failed To Deliver': 5,
};

const customers = [
  { name: 'Mr. John Deo', email: 'john@gmail.com', phone: '0777678340' },
  { name: 'Ms. Emma Deo', email: 'emma@gmail.com', phone: '0771234567' },
  { name: 'Mr. Kamal Perera', email: 'kamal@gmail.com', phone: '0712345678' },
  { name: 'Ms. Nadeesha Silva', email: 'nadeesha@gmail.com', phone: '0759876543' },
];

function historySteps(status) {
  const base = ['Confirmed', 'Received to origin warehouse', 'Assigned to destination rider'];
  switch (status) {
    case 'Draft': return ['Draft'];
    case 'Confirmed': return ['Confirmed'];
    case 'Cancelled': return ['Confirmed', 'Cancelled'];
    case 'Delivered': return [...base, 'Delivered'];
    case 'Partially Delivered': return [...base, 'Partially delivered'];
    case 'Rescheduled': return [...base, 'Rescheduled'];
    default: return [...base, 'Failed to deliver'];
  }
}

async function main() {
  const batch = db.batch();

  for (let i = 0; i < ORDER_COUNT; i++) {
    const orderNumber = `CFC${String(60300 + i).padStart(7, '0')}`;
    const status = statuses[i % statuses.length];
    const cod = 250 + 50 * (i % 5);
    const createdAt = new Date(2023, 5, 2 + i, 14, 49);
    const day = (n) => new Date(createdAt.getTime() + n * 86400000);
    const customer = customers[i % customers.length];
    const progress = progressByStatus[status];
    const last = route[route.length - 1];

    // Newest step first, as the Order History tab shows it
    const history = historySteps(status).reverse().map((step) => ({
      status: step,
      description: `Collected COD Rs. ${cod.toFixed(2)}. Rider: Test 09 Rider`,
      userName: 'Demo Admin',
      userRole: 'Super Admin',
    }));

    // No invoices for Draft / Cancelled orders (tests the empty state)
    const invoices = ['Draft', 'Cancelled'].includes(status)
      ? []
      : ['Approved', 'Deposited', 'Pending'].map((s) => ({
          status: s,
          amount: `LKR ${804 + 10 * i}`,
          userName: 'Demo Admin',
          userRole: 'Super Admin',
        }));

    const orderRef = db.collection('orders').doc(orderNumber);
    batch.set(orderRef, {
      orderNumber,
      status,
      cod,
      weightKg: 1 + (i % 3),
      createdAt: Timestamp.fromDate(createdAt),
      updatedAt: Timestamp.now(),
      merchantName: 'Iphone Store',
      merchantCode: 'MC-0002',
      pickupAddress: '280, Duplication Road, Colombo',
      originCity: 'Nugegoda',
      originWarehouse: 'Trans Express',
      customerName: customer.name,
      customerCity: 'Nugegoda',
      customerEmail: customer.email,
      customerPhone: customer.phone,
      destinationCity: 'Colombo 01',
      destinationWarehouse: 'Trans Express',
      history,
      invoices,
      tracking: {
        estimatedDelivery: Timestamp.fromDate(day(3)),
        origin: { name: 'Nugegoda', lat: route[0][0], lng: route[0][1] },
        destination: { name: 'Colombo 01', lat: last[0], lng: last[1] },
        current: {
          lat: route[progress][0],
          lng: route[progress][1],
          updatedAt: Timestamp.fromDate(day(1)),
        },
        waypoints: route.map(([lat, lng]) => ({ lat, lng })),
      },
    });

    // Remarks live in a sub-collection so the app can add new ones
    const remarks = [
      { id: 'r1', remarkedBy: 'Mr. John Deo', tags: [], date: new Date(2023, 5, 8, 20, 28), readBy: 1 },
      { id: 'r2', remarkedBy: 'Mr. Emma Deo', tags: [], date: new Date(2023, 5, 4, 20, 28), readBy: 2 },
      { id: 'r3', remarkedBy: 'Mr. John Deo', tags: ['Stock'], date: new Date(2023, 5, 11, 20, 28), readBy: 2 },
    ];
    for (const r of remarks) {
      batch.set(orderRef.collection('remarks').doc(r.id), {
        remarkedBy: r.remarkedBy,
        remark: 'Stock sold out',
        tags: r.tags,
        date: Timestamp.fromDate(r.date),
        readBy: r.readBy,
      });
    }
  }

  await batch.commit();
  console.log(`Seeded ${ORDER_COUNT} orders (with remarks).`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});