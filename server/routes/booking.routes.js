const express = require('express');
const router = express.Router();
const { Op } = require('sequelize');
const { Booking, Trip, User, Notification } = require('../models');
const { authenticate, isAdmin } = require('../middleware/auth');

// ─── Create Booking (Customer) ───────────────────────────
router.post('/', authenticate, async (req, res) => {
    try {
        const {
            trip_id, item_description, item_quantity, item_weight_kg, item_category,
            special_instructions, recipient_name, recipient_phone, recipient_address,
            pickup_address, pickup_date, pickup_time_slot
        } = req.body;

        if (!trip_id || !item_description || !recipient_name || !recipient_phone || !recipient_address) {
            return res.status(400).json({ message: 'Trip, item description, and recipient details are required.' });
        }

        const trip = await Trip.findByPk(trip_id);
        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        if (trip.status === 'completed' || trip.status === 'cancelled') {
            return res.status(400).json({ message: 'Cannot book on a completed or cancelled trip.' });
        }

        const booking_code = Booking.generateBookingCode();

        const booking = await Booking.create({
            booking_code,
            customer_id: req.user.id,
            trip_id,
            item_description,
            item_quantity: item_quantity || 1,
            item_weight_kg,
            item_category: item_category || 'others',
            special_instructions,
            recipient_name,
            recipient_phone,
            recipient_address,
            pickup_address,
            pickup_date,
            pickup_time_slot
        });

        // Update trip load
        if (item_weight_kg) {
            trip.current_load_kg = parseFloat(trip.current_load_kg || 0) + parseFloat(item_weight_kg);
            await trip.save();
        }

        // Notify admin
        const admins = await User.findAll({ where: { role: 'admin' } });
        const notifications = admins.map(admin => ({
            user_id: admin.id,
            title: 'New Booking',
            message: `${req.user.full_name} booked a shipment (${booking_code}) for the ${trip.origin} → ${trip.destination} trip.`,
            type: 'booking_update',
            reference_id: booking.id,
            reference_type: 'booking'
        }));
        await Notification.bulkCreate(notifications);

        res.status(201).json({ message: 'Booking created successfully.', booking });
    } catch (error) {
        console.error('Create booking error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Get All Bookings ────────────────────────────────────
router.get('/', authenticate, async (req, res) => {
    try {
        const { trip_id, pickup_status, delivery_status, payment_status, page = 1, limit = 20 } = req.query;
        const where = {};

        // Customers see only their bookings
        if (req.user.role === 'customer') {
            where.customer_id = req.user.id;
        }

        if (trip_id) where.trip_id = trip_id;
        if (pickup_status) where.pickup_status = pickup_status;
        if (delivery_status) where.delivery_status = delivery_status;
        if (payment_status) where.payment_status = payment_status;

        const offset = (page - 1) * limit;
        const { count, rows: bookings } = await Booking.findAndCountAll({
            where,
            include: [
                { model: User, as: 'customer', attributes: ['id', 'full_name', 'phone', 'email'] },
                { model: Trip, as: 'trip', attributes: ['id', 'origin', 'destination', 'departure_date', 'status'] }
            ],
            order: [['created_at', 'DESC']],
            limit: parseInt(limit),
            offset: parseInt(offset)
        });

        res.json({
            bookings,
            pagination: {
                total: count,
                page: parseInt(page),
                limit: parseInt(limit),
                totalPages: Math.ceil(count / limit)
            }
        });
    } catch (error) {
        console.error('Get bookings error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Get Booking by ID ───────────────────────────────────
router.get('/:id', authenticate, async (req, res) => {
    try {
        const booking = await Booking.findByPk(req.params.id, {
            include: [
                { model: User, as: 'customer', attributes: ['id', 'full_name', 'phone', 'email', 'address'] },
                {
                    model: Trip, as: 'trip',
                    attributes: ['id', 'origin', 'destination', 'departure_date', 'estimated_arrival', 'status']
                }
            ]
        });

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found.' });
        }

        // Customers can only see their own bookings
        if (req.user.role === 'customer' && booking.customer_id !== req.user.id) {
            return res.status(403).json({ message: 'Access denied.' });
        }

        res.json({ booking });
    } catch (error) {
        console.error('Get booking error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Track Booking by Code ───────────────────────────────
router.get('/track/:code', async (req, res) => {
    try {
        const booking = await Booking.findOne({
            where: { booking_code: req.params.code },
            include: [
                { model: Trip, as: 'trip', attributes: ['origin', 'destination', 'departure_date', 'status'] }
            ],
            attributes: ['booking_code', 'item_description', 'pickup_status', 'delivery_status', 'created_at']
        });

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found. Check the tracking code.' });
        }

        res.json({ booking });
    } catch (error) {
        console.error('Track booking error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Booking (Customer) ───────────────────────────
router.put('/:id', authenticate, async (req, res) => {
    try {
        const booking = await Booking.findByPk(req.params.id);
        if (!booking) {
            return res.status(404).json({ message: 'Booking not found.' });
        }

        if (req.user.role === 'customer' && booking.customer_id !== req.user.id) {
            return res.status(403).json({ message: 'Access denied.' });
        }

        // Customers can only update if pickup is still pending
        if (req.user.role === 'customer' && booking.pickup_status !== 'pending') {
            return res.status(400).json({ message: 'Cannot modify booking after pickup is scheduled.' });
        }

        const allowed = ['item_description', 'item_quantity', 'item_weight_kg', 'item_category',
            'special_instructions', 'recipient_name', 'recipient_phone', 'recipient_address',
            'pickup_address', 'pickup_date', 'pickup_time_slot'];

        allowed.forEach(field => {
            if (req.body[field] !== undefined) booking[field] = req.body[field];
        });

        // Admin can update additional fields
        if (req.user.role === 'admin') {
            if (req.body.price !== undefined) booking.price = req.body.price;
        }

        await booking.save();

        res.json({ message: 'Booking updated successfully.', booking });
    } catch (error) {
        console.error('Update booking error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Pickup Status (Admin) ────────────────────────
router.put('/:id/pickup-status', authenticate, isAdmin, async (req, res) => {
    try {
        const { pickup_status, pickup_date, pickup_time_slot } = req.body;
        const booking = await Booking.findByPk(req.params.id, {
            include: [{ model: Trip, as: 'trip' }]
        });

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found.' });
        }

        booking.pickup_status = pickup_status;
        if (pickup_date) booking.pickup_date = pickup_date;
        if (pickup_time_slot) booking.pickup_time_slot = pickup_time_slot;
        await booking.save();

        // Notify customer
        const statusMessages = {
            scheduled: `Your pickup for booking ${booking.booking_code} has been scheduled for ${pickup_date || 'soon'}.`,
            picked_up: `Your item (${booking.booking_code}) has been picked up!`,
            cancelled: `Pickup for booking ${booking.booking_code} has been cancelled.`
        };

        await Notification.create({
            user_id: booking.customer_id,
            title: `Pickup ${pickup_status.replace('_', ' ')}`,
            message: statusMessages[pickup_status] || `Pickup status updated to: ${pickup_status}`,
            type: 'booking_update',
            reference_id: booking.id,
            reference_type: 'booking'
        });

        res.json({ message: 'Pickup status updated.', booking });
    } catch (error) {
        console.error('Update pickup status error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Delivery Status (Admin) ──────────────────────
router.put('/:id/delivery-status', authenticate, isAdmin, async (req, res) => {
    try {
        const { delivery_status } = req.body;
        const booking = await Booking.findByPk(req.params.id);

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found.' });
        }

        booking.delivery_status = delivery_status;
        if (delivery_status === 'delivered') {
            booking.delivered_at = new Date();
        }
        await booking.save();

        // Notify customer
        const statusMessages = {
            in_transit: `Your item (${booking.booking_code}) is now in transit!`,
            out_for_delivery: `Your item (${booking.booking_code}) is out for delivery!`,
            delivered: `Your item (${booking.booking_code}) has been delivered successfully!`,
            failed: `Delivery attempt for ${booking.booking_code} failed. We'll retry soon.`
        };

        await Notification.create({
            user_id: booking.customer_id,
            title: delivery_status === 'delivered' ? 'Item Delivered! 🎉' : `Delivery Update`,
            message: statusMessages[delivery_status] || `Delivery status: ${delivery_status}`,
            type: delivery_status === 'delivered' ? 'delivery_complete' : 'booking_update',
            reference_id: booking.id,
            reference_type: 'booking'
        });

        res.json({ message: 'Delivery status updated.', booking });
    } catch (error) {
        console.error('Update delivery status error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Payment Status (Admin) ───────────────────────
router.put('/:id/payment', authenticate, isAdmin, async (req, res) => {
    try {
        const { payment_status, price } = req.body;
        const booking = await Booking.findByPk(req.params.id);

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found.' });
        }

        if (payment_status) booking.payment_status = payment_status;
        if (price !== undefined) booking.price = price;
        await booking.save();

        res.json({ message: 'Payment updated.', booking });
    } catch (error) {
        console.error('Update payment error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
