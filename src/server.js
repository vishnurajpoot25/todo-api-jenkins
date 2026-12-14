const app = require('./app');
const PORT = process.env.APP_PORT;
app.listen(PORT, () => console.log(`Todo API port ${PORT} par chal rahi hai`));
