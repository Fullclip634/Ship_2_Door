const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const TripUpdate = sequelize.define('TripUpdate', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    trip_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    admin_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    message: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    update_type: {
        type: DataTypes.ENUM('departure', 'in_transit', 'delay', 'arrival', 'weather', 'general'),
        defaultValue: 'general'
    }
}, {
    tableName: 'trip_updates',
    updatedAt: false
});

module.exports = TripUpdate;
