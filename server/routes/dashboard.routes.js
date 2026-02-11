const express = require('express');
const router = express.Router();
const { Op, fn, col, literal } = require('sequelize');
const { User, Trip, Booking, Notification } = require('../models');
const { authenticate, isAdmin } = require('../middleware/auth');

// ─── Admin Dashboard Stats ──────────────────────────────
router.get('/stats', authenticate, isAdmin, async (req, res) => {
    try {
        const totalCustomers = await User.count({ where: { role: 'customer' } });
        const activeTrips = await Trip.count({
            where: { status: { [Op.in]: ['upcoming', 'departed', 'in_transit'] } }
        });
        const totalBookings = await Booking.count();
        const pendingPickups = await Booking.count({ where: { pickup_status: 'pending' } });
        const inTransitBookings = await Booking.count({ where: { delivery_status: 'in_transit' } });
        const deliveredBookings = await Booking.count({ where: { delivery_status: 'delivered' } });

        const totalRevenue = await Booking.sum('price', {
            where: { payment_status: 'paid' }
        }) || 0;

        const unpaidAmount = await Booking.sum('price', {
            where: { payment_status: 'unpaid', price: { [Op.gt]: 0 } }
        }) || 0;

        // Monthly stats (current month)
        const startOfMonth = new Date();
        startOfMonth.setDate(1);
        startOfMonth.setHours(0, 0, 0, 0);

        const monthlyBookings = await Booking.count({
            where: { created_at: { [Op.gte]: startOfMonth } }
        });

        const monthlyRevenue = await Booking.sum('price', {
            where: { payment_status: 'paid', created_at: { [Op.gte]: startOfMonth } }
        }) || 0;

        res.json({
            stats: {
                totalCustomers,
                activeTrips,
                totalBookings,
                pendingPickups,
                inTransitBookings,
                deliveredBookings,
                totalRevenue,
                unpaidAmount,
                monthlyBookings,
                monthlyRevenue
            }
        });
    } catch (error) {
        console.error('Dashboard stats error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Recent Bookings ─────────────────────────────────────
router.get('/recent-bookings', authenticate, isAdmin, async (req, res) => {
    try {
        const bookings = await Booking.findAll({
            include: [
                { model: User, as: 'customer', attributes: ['id', 'full_name', 'phone'] },
                { model: Trip, as: 'trip', attributes: ['id', 'origin', 'destination', 'departure_date'] }
            ],
            order: [['created_at', 'DESC']],
            limit: 10
        });

        res.json({ bookings });
    } catch (error) {
        console.error('Recent bookings error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Customer Dashboard Stats ────────────────────────────
router.get('/customer-stats', authenticate, async (req, res) => {
    try {
        const activeBookings = await Booking.count({
            where: {
                customer_id: req.user.id,
                delivery_status: { [Op.in]: ['pending', 'in_transit', 'out_for_delivery'] }
            }
        });

        const completedBookings = await Booking.count({
            where: { customer_id: req.user.id, delivery_status: 'delivered' }
        });

        const totalBookings = await Booking.count({
            where: { customer_id: req.user.id }
        });

        const unreadNotifications = await Notification.count({
            where: { user_id: req.user.id, is_read: false }
        });

        res.json({
            stats: {
                activeBookings,
                completedBookings,
                totalBookings,
                unreadNotifications
            }
        });
    } catch (error) {
        console.error('Customer stats error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
