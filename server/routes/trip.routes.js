const express = require('express');
const router = express.Router();
const { Op } = require('sequelize');
const { Trip, TripUpdate, Booking, User, Notification } = require('../models');
const { authenticate, isAdmin } = require('../middleware/auth');

// ─── Create Trip (Admin) ─────────────────────────────────
router.post('/', authenticate, isAdmin, async (req, res) => {
    try {
        const { origin, destination, departure_date, estimated_arrival, vehicle_info, notes, max_capacity_kg } = req.body;

        if (!origin || !destination || !departure_date) {
            return res.status(400).json({ message: 'Origin, destination, and departure date are required.' });
        }

        if (origin === destination) {
            return res.status(400).json({ message: 'Origin and destination must be different.' });
        }

        const trip = await Trip.create({
            admin_id: req.user.id,
            origin,
            destination,
            departure_date,
            estimated_arrival,
            vehicle_info,
            notes,
            max_capacity_kg
        });

        // Notify all active customers about new trip
        const customers = await User.findAll({ where: { role: 'customer', is_active: true } });
        const notifications = customers.map(c => ({
            user_id: c.id,
            title: 'New Trip Available',
            message: `A new trip from ${origin} to ${destination} is scheduled for ${departure_date}.`,
            type: 'announcement',
            reference_id: trip.id,
            reference_type: 'trip'
        }));
        await Notification.bulkCreate(notifications);

        res.status(201).json({ message: 'Trip created successfully.', trip });
    } catch (error) {
        console.error('Create trip error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Get All Trips ───────────────────────────────────────
router.get('/', authenticate, async (req, res) => {
    try {
        const { status, origin, destination, page = 1, limit = 20 } = req.query;
        const where = {};

        if (status) where.status = status;
        if (origin) where.origin = origin;
        if (destination) where.destination = destination;

        const offset = (page - 1) * limit;
        const { count, rows: trips } = await Trip.findAndCountAll({
            where,
            include: [
                { model: User, as: 'admin', attributes: ['id', 'full_name'] },
                { model: TripUpdate, as: 'updates', order: [['created_at', 'DESC']], limit: 5 }
            ],
            order: [['departure_date', 'DESC']],
            limit: parseInt(limit),
            offset: parseInt(offset)
        });

        res.json({
            trips,
            pagination: {
                total: count,
                page: parseInt(page),
                limit: parseInt(limit),
                totalPages: Math.ceil(count / limit)
            }
        });
    } catch (error) {
        console.error('Get trips error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Get Trip by ID ──────────────────────────────────────
router.get('/:id', authenticate, async (req, res) => {
    try {
        const trip = await Trip.findByPk(req.params.id, {
            include: [
                { model: User, as: 'admin', attributes: ['id', 'full_name'] },
                { model: TripUpdate, as: 'updates', order: [['created_at', 'DESC']] },
                {
                    model: Booking,
                    as: 'bookings',
                    include: [{ model: User, as: 'customer', attributes: ['id', 'full_name', 'phone'] }]
                }
            ]
        });

        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        // If customer, only show their own bookings
        if (req.user.role === 'customer') {
            trip.bookings = trip.bookings.filter(b => b.customer_id === req.user.id);
        }

        res.json({ trip });
    } catch (error) {
        console.error('Get trip error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Trip (Admin) ─────────────────────────────────
router.put('/:id', authenticate, isAdmin, async (req, res) => {
    try {
        const trip = await Trip.findByPk(req.params.id);
        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        const { origin, destination, departure_date, estimated_arrival, vehicle_info, notes, max_capacity_kg } = req.body;

        if (origin) trip.origin = origin;
        if (destination) trip.destination = destination;
        if (departure_date) trip.departure_date = departure_date;
        if (estimated_arrival !== undefined) trip.estimated_arrival = estimated_arrival;
        if (vehicle_info !== undefined) trip.vehicle_info = vehicle_info;
        if (notes !== undefined) trip.notes = notes;
        if (max_capacity_kg !== undefined) trip.max_capacity_kg = max_capacity_kg;

        await trip.save();

        res.json({ message: 'Trip updated successfully.', trip });
    } catch (error) {
        console.error('Update trip error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Trip Status (Admin) ──────────────────────────
router.put('/:id/status', authenticate, isAdmin, async (req, res) => {
    try {
        const { status } = req.body;
        const trip = await Trip.findByPk(req.params.id);

        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        trip.status = status;
        if (status === 'arrived') {
            trip.actual_arrival = new Date();
        }
        await trip.save();

        // Notify all customers with bookings on this trip
        const bookings = await Booking.findAll({ where: { trip_id: trip.id } });
        const customerIds = [...new Set(bookings.map(b => b.customer_id))];

        const statusMessages = {
            departed: `Your trip from ${trip.origin} to ${trip.destination} has departed!`,
            in_transit: `Your shipment is now in transit from ${trip.origin} to ${trip.destination}.`,
            arrived: `The trip from ${trip.origin} has arrived in ${trip.destination}!`,
            completed: `All deliveries for the ${trip.origin} → ${trip.destination} trip are complete.`,
            cancelled: `The trip from ${trip.origin} to ${trip.destination} has been cancelled.`
        };

        const notifications = customerIds.map(cid => ({
            user_id: cid,
            title: `Trip ${status.replace('_', ' ').toUpperCase()}`,
            message: statusMessages[status] || `Trip status updated to: ${status}`,
            type: 'trip_update',
            reference_id: trip.id,
            reference_type: 'trip'
        }));

        if (notifications.length > 0) {
            await Notification.bulkCreate(notifications);
        }

        res.json({ message: 'Trip status updated.', trip });
    } catch (error) {
        console.error('Update trip status error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Post Trip Update / Broadcast (Admin) ────────────────
router.post('/:id/updates', authenticate, isAdmin, async (req, res) => {
    try {
        const { message, update_type } = req.body;
        const trip = await Trip.findByPk(req.params.id);

        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        if (!message) {
            return res.status(400).json({ message: 'Update message is required.' });
        }

        const update = await TripUpdate.create({
            trip_id: trip.id,
            admin_id: req.user.id,
            message,
            update_type: update_type || 'general'
        });

        // Broadcast to all customers with bookings on this trip
        const bookings = await Booking.findAll({ where: { trip_id: trip.id } });
        const customerIds = [...new Set(bookings.map(b => b.customer_id))];

        const notifications = customerIds.map(cid => ({
            user_id: cid,
            title: `Trip Update: ${update_type || 'General'}`,
            message,
            type: 'trip_update',
            reference_id: trip.id,
            reference_type: 'trip'
        }));

        if (notifications.length > 0) {
            await Notification.bulkCreate(notifications);
        }

        res.status(201).json({
            message: `Update broadcasted to ${customerIds.length} customers.`,
            update
        });
    } catch (error) {
        console.error('Post trip update error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Delete Trip (Admin) ─────────────────────────────────
router.delete('/:id', authenticate, isAdmin, async (req, res) => {
    try {
        const trip = await Trip.findByPk(req.params.id);
        if (!trip) {
            return res.status(404).json({ message: 'Trip not found.' });
        }

        const bookingCount = await Booking.count({ where: { trip_id: trip.id } });
        if (bookingCount > 0) {
            return res.status(400).json({ message: 'Cannot delete trip with existing bookings. Cancel it instead.' });
        }

        await trip.destroy();
        res.json({ message: 'Trip deleted successfully.' });
    } catch (error) {
        console.error('Delete trip error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
