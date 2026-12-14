const app = require('./app');
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Todo API port ${PORT} par chal rahi hai`));
