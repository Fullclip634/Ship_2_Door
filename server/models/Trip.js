const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Trip = sequelize.define('Trip', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    admin_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    origin: {
        type: DataTypes.ENUM('Manila', 'Bohol'),
        allowNull: false
    },
    destination: {
        type: DataTypes.ENUM('Manila', 'Bohol'),
        allowNull: false
    },
    departure_date: {
        type: DataTypes.DATEONLY,
        allowNull: false
    },
    estimated_arrival: {
        type: DataTypes.DATEONLY,
        allowNull: true
    },
    actual_arrival: {
        type: DataTypes.DATEONLY,
        allowNull: true
    },
    status: {
        type: DataTypes.ENUM('upcoming', 'departed', 'in_transit', 'arrived', 'completed', 'cancelled'),
        defaultValue: 'upcoming'
    },
    vehicle_info: {
        type: DataTypes.STRING(255),
        allowNull: true
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    max_capacity_kg: {
        type: DataTypes.DECIMAL(10, 2),
        allowNull: true
    },
    current_load_kg: {
        type: DataTypes.DECIMAL(10, 2),
        defaultValue: 0
    }
}, {
    tableName: 'trips'
});

module.exports = Trip;
