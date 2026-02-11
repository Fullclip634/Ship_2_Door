const express = require('express');
const router = express.Router();
const { Notification } = require('../models');
const { authenticate } = require('../middleware/auth');

// ─── Get User Notifications ─────────────────────────────
router.get('/', authenticate, async (req, res) => {
    try {
        const { page = 1, limit = 30, unread_only } = req.query;
        const where = { user_id: req.user.id };

        if (unread_only === 'true') {
            where.is_read = false;
        }

        const offset = (page - 1) * limit;
        const { count, rows: notifications } = await Notification.findAndCountAll({
            where,
            order: [['created_at', 'DESC']],
            limit: parseInt(limit),
            offset: parseInt(offset)
        });

        const unread_count = await Notification.count({
            where: { user_id: req.user.id, is_read: false }
        });

        res.json({
            notifications,
            unread_count,
            pagination: {
                total: count,
                page: parseInt(page),
                limit: parseInt(limit),
                totalPages: Math.ceil(count / limit)
            }
        });
    } catch (error) {
        console.error('Get notifications error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Mark Notification as Read ───────────────────────────
router.put('/:id/read', authenticate, async (req, res) => {
    try {
        const notification = await Notification.findOne({
            where: { id: req.params.id, user_id: req.user.id }
        });

        if (!notification) {
            return res.status(404).json({ message: 'Notification not found.' });
        }

        notification.is_read = true;
        await notification.save();

        res.json({ message: 'Notification marked as read.' });
    } catch (error) {
        console.error('Mark read error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Mark All as Read ────────────────────────────────────
router.put('/read-all', authenticate, async (req, res) => {
    try {
        await Notification.update(
            { is_read: true },
            { where: { user_id: req.user.id, is_read: false } }
        );

        res.json({ message: 'All notifications marked as read.' });
    } catch (error) {
        console.error('Mark all read error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
