const express = require('express');
const router = express.Router();
const { Announcement, User, Notification } = require('../models');
const { authenticate, isAdmin } = require('../middleware/auth');

// ─── Create Announcement (Admin) ─────────────────────────
router.post('/', authenticate, isAdmin, async (req, res) => {
    try {
        const { title, message, announcement_type } = req.body;

        if (!title || !message) {
            return res.status(400).json({ message: 'Title and message are required.' });
        }

        const announcement = await Announcement.create({
            admin_id: req.user.id,
            title,
            message,
            announcement_type: announcement_type || 'general'
        });

        // Notify all active customers
        const customers = await User.findAll({ where: { role: 'customer', is_active: true } });
        const notifications = customers.map(c => ({
            user_id: c.id,
            title: `📢 ${title}`,
            message,
            type: 'announcement',
            reference_id: announcement.id,
            reference_type: 'announcement'
        }));

        if (notifications.length > 0) {
            await Notification.bulkCreate(notifications);
        }

        res.status(201).json({
            message: `Announcement posted to ${customers.length} customers.`,
            announcement
        });
    } catch (error) {
        console.error('Create announcement error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Get Announcements ───────────────────────────────────
router.get('/', authenticate, async (req, res) => {
    try {
        const where = {};

        // Customers only see active announcements
        if (req.user.role === 'customer') {
            where.is_active = true;
        }

        const announcements = await Announcement.findAll({
            where,
            include: [{ model: User, as: 'admin', attributes: ['id', 'full_name'] }],
            order: [['created_at', 'DESC']]
        });

        res.json({ announcements });
    } catch (error) {
        console.error('Get announcements error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Announcement (Admin) ─────────────────────────
router.put('/:id', authenticate, isAdmin, async (req, res) => {
    try {
        const announcement = await Announcement.findByPk(req.params.id);
        if (!announcement) {
            return res.status(404).json({ message: 'Announcement not found.' });
        }

        const { title, message, announcement_type, is_active } = req.body;
        if (title) announcement.title = title;
        if (message) announcement.message = message;
        if (announcement_type) announcement.announcement_type = announcement_type;
        if (is_active !== undefined) announcement.is_active = is_active;

        await announcement.save();

        res.json({ message: 'Announcement updated.', announcement });
    } catch (error) {
        console.error('Update announcement error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Delete Announcement (Admin) ─────────────────────────
router.delete('/:id', authenticate, isAdmin, async (req, res) => {
    try {
        const announcement = await Announcement.findByPk(req.params.id);
        if (!announcement) {
            return res.status(404).json({ message: 'Announcement not found.' });
        }

        await announcement.destroy();
        res.json({ message: 'Announcement deleted.' });
    } catch (error) {
        console.error('Delete announcement error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
