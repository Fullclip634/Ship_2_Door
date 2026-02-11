const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { OAuth2Client } = require('google-auth-library');
const { User } = require('../models');
const { authenticate } = require('../middleware/auth');

const generateToken = (user) => {
    return jwt.sign(
        { id: user.id, email: user.email, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
};

// ─── Register ────────────────────────────────────────────
router.post('/register', async (req, res) => {
    try {
        const { full_name, email, phone, password, address, barangay, municipality, province } = req.body;

        if (!full_name || !email || !password) {
            return res.status(400).json({ message: 'Full name, email, and password are required.' });
        }

        if (password.length < 6) {
            return res.status(400).json({ message: 'Password must be at least 6 characters.' });
        }

        const existing = await User.findOne({ where: { email } });
        if (existing) {
            return res.status(409).json({ message: 'Email is already registered.' });
        }

        const user = await User.create({
            full_name,
            email,
            phone,
            password_hash: password,
            role: 'customer',
            address,
            barangay,
            municipality,
            province: province || 'Bohol',
            auth_provider: 'local'
        });

        const token = generateToken(user);

        res.status(201).json({
            message: 'Account created successfully.',
            token,
            user: user.toSafeJSON()
        });
    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({ message: 'Server error during registration.' });
    }
});

// ─── Login ───────────────────────────────────────────────
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({ message: 'Email and password are required.' });
        }

        const user = await User.findOne({ where: { email } });
        if (!user) {
            return res.status(401).json({ message: 'Invalid email or password.' });
        }

        if (!user.is_active) {
            return res.status(403).json({ message: 'Account is deactivated.' });
        }

        if (user.auth_provider === 'google' && !user.password_hash) {
            return res.status(400).json({ message: 'This account uses Google Sign-In.' });
        }

        const isValid = await user.validatePassword(password);
        if (!isValid) {
            return res.status(401).json({ message: 'Invalid email or password.' });
        }

        const token = generateToken(user);

        res.json({
            message: 'Login successful.',
            token,
            user: user.toSafeJSON()
        });
    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({ message: 'Server error during login.' });
    }
});

// ─── Google Sign-In ──────────────────────────────────────
router.post('/google', async (req, res) => {
    try {
        const { id_token } = req.body;

        if (!id_token) {
            return res.status(400).json({ message: 'Google ID token is required.' });
        }

        // Verify the Google token
        const client = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);
        const ticket = await client.verifyIdToken({
            idToken: id_token,
            audience: process.env.GOOGLE_CLIENT_ID
        });

        const payload = ticket.getPayload();
        const { sub: googleId, email, name, picture } = payload;

        // Check if user exists by Google ID or email
        let user = await User.findOne({
            where: { google_id: googleId }
        });

        if (!user) {
            user = await User.findOne({ where: { email } });

            if (user) {
                // Link Google account to existing email account
                user.google_id = googleId;
                user.auth_provider = 'google';
                if (picture && !user.profile_photo) {
                    user.profile_photo = picture;
                }
                await user.save();
            } else {
                // Create new user
                user = await User.create({
                    full_name: name,
                    email,
                    google_id: googleId,
                    profile_photo: picture,
                    role: 'customer',
                    auth_provider: 'google'
                });
            }
        }

        if (!user.is_active) {
            return res.status(403).json({ message: 'Account is deactivated.' });
        }

        const token = generateToken(user);

        res.json({
            message: 'Google sign-in successful.',
            token,
            user: user.toSafeJSON()
        });
    } catch (error) {
        console.error('Google auth error:', error);
        res.status(500).json({ message: 'Google authentication failed.' });
    }
});

// ─── Get Current User ────────────────────────────────────
router.get('/me', authenticate, async (req, res) => {
    try {
        res.json({ user: req.user.toSafeJSON() });
    } catch (error) {
        console.error('Get profile error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Update Profile ──────────────────────────────────────
router.put('/profile', authenticate, async (req, res) => {
    try {
        const { full_name, phone, address, barangay, municipality, province } = req.body;
        const user = req.user;

        if (full_name) user.full_name = full_name;
        if (phone !== undefined) user.phone = phone;
        if (address !== undefined) user.address = address;
        if (barangay !== undefined) user.barangay = barangay;
        if (municipality !== undefined) user.municipality = municipality;
        if (province !== undefined) user.province = province;

        await user.save();

        res.json({
            message: 'Profile updated successfully.',
            user: user.toSafeJSON()
        });
    } catch (error) {
        console.error('Update profile error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

// ─── Change Password ─────────────────────────────────────
router.put('/change-password', authenticate, async (req, res) => {
    try {
        const { current_password, new_password } = req.body;

        if (!current_password || !new_password) {
            return res.status(400).json({ message: 'Current and new password are required.' });
        }

        if (new_password.length < 6) {
            return res.status(400).json({ message: 'New password must be at least 6 characters.' });
        }

        const user = req.user;
        const isValid = await user.validatePassword(current_password);
        if (!isValid) {
            return res.status(401).json({ message: 'Current password is incorrect.' });
        }

        user.password_hash = new_password;
        await user.save();

        res.json({ message: 'Password changed successfully.' });
    } catch (error) {
        console.error('Change password error:', error);
        res.status(500).json({ message: 'Server error.' });
    }
});

module.exports = router;
