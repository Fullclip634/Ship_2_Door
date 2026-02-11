const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Notification = sequelize.define('Notification', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    user_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    title: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    message: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    type: {
        type: DataTypes.ENUM('trip_update', 'booking_update', 'announcement', 'pickup_reminder', 'delivery_complete', 'general'),
        defaultValue: 'general'
    },
    is_read: {
        type: DataTypes.BOOLEAN,
        defaultValue: false
    },
    reference_id: {
        type: DataTypes.INTEGER,
        allowNull: true
    },
    reference_type: {
        type: DataTypes.STRING(50),
        allowNull: true
    }
}, {
    tableName: 'notifications',
    updatedAt: false
});

module.exports = Notification;
