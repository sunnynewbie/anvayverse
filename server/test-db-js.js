require('./src/db');
console.log('db module loaded');
const { connect, ping } = require('./src/db');
connect().then(() => {
  console.log('Connected!');
  return ping();
}).then(() => {
  console.log('Ping OK');
  process.exit(0);
}).catch(e => {
  console.error('Error:', e.message);
  process.exit(1);
});