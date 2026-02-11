const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Booking = sequelize.define('Booking', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    booking_code: {
        type: DataTypes.STRING(20),
        unique: true,
        allowNull: false
    },
    customer_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    trip_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    item_description: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    item_quantity: {
        type: DataTypes.INTEGER,
        defaultValue: 1
    },
    item_weight_kg: {
        type: DataTypes.DECIMAL(10, 2),
        allowNull: true
    },
    item_category: {
        type: DataTypes.ENUM('documents', 'clothing', 'electronics', 'food', 'furniture', 'appliance', 'others'),
        defaultValue: 'others'
    },
    special_instructions: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    recipient_name: {
        type: DataTypes.STRING(255),
        allowNull: false
    },
    recipient_phone: {
        type: DataTypes.STRING(20),
        allowNull: false
    },
    recipient_address: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    pickup_address: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    pickup_date: {
        type: DataTypes.DATEONLY,
        allowNull: true
    },
    pickup_time_slot: {
        type: DataTypes.STRING(50),
        allowNull: true
    },
    pickup_status: {
        type: DataTypes.ENUM('pending', 'scheduled', 'picked_up', 'cancelled'),
        defaultValue: 'pending'
    },
    delivery_status: {
        type: DataTypes.ENUM('pending', 'in_transit', 'out_for_delivery', 'delivered', 'failed'),
        defaultValue: 'pending'
    },
    price: {
        type: DataTypes.DECIMAL(10, 2),
        defaultValue: 0
    },
    payment_status: {
        type: DataTypes.ENUM('unpaid', 'paid'),
        defaultValue: 'unpaid'
    },
    delivery_proof_photo: {
        type: DataTypes.STRING(500),
        allowNull: true
    },
    delivered_at: {
        type: DataTypes.DATE,
        allowNull: true
    }
}, {
    tableName: 'bookings'
});

// Generate unique booking code
Booking.generateBookingCode = () => {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let code = 'S2D-';
    for (let i = 0; i < 8; i++) {
        code += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return code;
};

module.exports = Booking;
