// Command line: node tools/seed/update_status.js <orderNumber> "<status>"
const { updateOrderStatus, STATUSES } = require('./status_service');

const [orderNumber, ...rest] = process.argv.slice(2);
const status = rest.join(' ');

if (!orderNumber || !status) {
  console.log('Usage: node tools/seed/update_status.js <orderNumber> "<status>"');
  console.log('Statuses: ' + STATUSES.join(', '));
  process.exit(1);
}

updateOrderStatus(orderNumber, status)
  .then((result) => {
    console.log(result);
    process.exit(0);
  })
  .catch((e) => {
    console.error(e.message);
    process.exit(1);
  });