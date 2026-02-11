const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });

async function seed() {
    // Connect without database selected to be able to drop it
    const connection = await mysql.createConnection({
        host: process.env.DB_HOST,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD,
        port: process.env.DB_PORT,
        multipleStatements: true
    });

    try {
        console.log('Connected to MySQL...');

        console.log('Dropping existing database if any...');
        await connection.query('DROP DATABASE IF EXISTS ship2door');

        console.log('Creating database...');
        await connection.query('CREATE DATABASE ship2door');
        await connection.query('USE ship2door');

        const schemaSql = fs.readFileSync(path.join(__dirname, '../database/schema.sql'), 'utf8');

        // Remove the CREATE DATABASE and USE lines from schema sql since we just did it
        // or just run it, as CREATE DATABASE IF NOT EXISTS is harmless, 
        // but USE ship2door is good.
        // However, the schema.sql already has CREATE DATABASE IF NOT EXISTS...
        // Let's just run schemaSql now that we dropped the old one.

        console.log('Executing schema.sql...');
        await connection.query(schemaSql);

        console.log('Database seeded successfully!');
    } catch (error) {
        console.error('Error seeding database:', error);
    } finally {
        await connection.end();
    }
}

seed();
