require('dotenv').config();
const express = require('express');
const wasteTypeRoutes = require('./routes/wasteTypeRoutes');

const app = express();
app.use(express.json());

app.get('/', (req, res) => res.json({ message: 'Ecosetor API berjalan' }));
app.use('/api/waste-types', wasteTypeRoutes);

app.use((req, res) => res.status(404).json({ success: false, message: 'Route tidak ditemukan' }));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server berjalan di http://localhost:${PORT}`));
