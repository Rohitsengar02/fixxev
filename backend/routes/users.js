const express = require('express');
const router = express.Router();
const User = require('../models/User');

// @route   POST api/users/sync
// @desc    Sync user data after Google Sign-In (Create or Update)
// @access  Public (should ideally use Firebase/JWT verify middleware)
router.post('/sync', async (req, res) => {
    try {
        const { uid, email, displayName, photoURL, phoneNumber } = req.body;

        if (!uid || !email) {
            return res.status(400).json({ message: 'UID and Email are required' });
        }

        let user = await User.findOne({ uid });

        if (user) {
            // Update existing user
            user.displayName = displayName || user.displayName;
            user.photoURL = photoURL || user.photoURL;
            user.phoneNumber = phoneNumber || user.phoneNumber;
            user.updatedAt = Date.now();
            await user.save();
            return res.status(200).json({ message: 'User updated', user });
        } else {
            // Create new user
            user = new User({
                uid,
                email,
                displayName,
                photoURL,
                phoneNumber
            });
            await user.save();
            return res.status(201).json({ message: 'User created', user });
        }
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   GET api/users/:uid
// @desc    Get user by UID
// @access  Public
router.get('/:uid', async (req, res) => {
    try {
        const user = await User.findOne({ uid: req.params.uid });
        if (!user) {
            return res.status(404).json({ message: 'User not found' });
        }
        res.json(user);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

// @route   GET api/users
// @desc    Get all users
// @access  Public (should be Admin)
router.get('/', async (req, res) => {
    try {
        const users = await User.find().sort({ createdAt: -1 });
        res.json(users);
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server Error');
    }
});

module.exports = router;
