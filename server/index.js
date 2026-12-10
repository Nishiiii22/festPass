const express = require('express');
const pool = require('./db');

const app = express();

app.use(express.json());

app.get('/api/health', async (req, res) => {
    try {
        await pool.query('SELECT 1');

        res.json({
            status: 'ok',
            db: 'connected'
        });
    } catch (err) {
        console.error(err);

        res.status(500).json({
            status: 'error',
            db: 'disconnected'
        });
    }
});

const port = process.env.PORT || 5000;

app.listen(port, () => {
    console.log(`Server running on port ${port}`);
});