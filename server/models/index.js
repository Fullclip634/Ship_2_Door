const User = require('./User');
const Trip = require('./Trip');
const Booking = require('./Booking');
const TripUpdate = require('./TripUpdate');
const Announcement = require('./Announcement');
const Notification = require('./Notification');

// =====================================================
// Associations
// =====================================================

// Trip belongs to admin (User)
Trip.belongsTo(User, { foreignKey: 'admin_id', as: 'admin' });
User.hasMany(Trip, { foreignKey: 'admin_id', as: 'trips' });

// Booking belongs to Customer and Trip
Booking.belongsTo(User, { foreignKey: 'customer_id', as: 'customer' });
Booking.belongsTo(Trip, { foreignKey: 'trip_id', as: 'trip' });
User.hasMany(Booking, { foreignKey: 'customer_id', as: 'bookings' });
Trip.hasMany(Booking, { foreignKey: 'trip_id', as: 'bookings' });

// TripUpdate belongs to Trip and Admin
TripUpdate.belongsTo(Trip, { foreignKey: 'trip_id', as: 'trip' });
TripUpdate.belongsTo(User, { foreignKey: 'admin_id', as: 'admin' });
Trip.hasMany(TripUpdate, { foreignKey: 'trip_id', as: 'updates' });

// Announcement belongs to Admin
Announcement.belongsTo(User, { foreignKey: 'admin_id', as: 'admin' });
User.hasMany(Announcement, { foreignKey: 'admin_id', as: 'announcements' });

// Notification belongs to User
Notification.belongsTo(User, { foreignKey: 'user_id', as: 'user' });
User.hasMany(Notification, { foreignKey: 'user_id', as: 'notifications' });

module.exports = {
    User,
    Trip,
    Booking,
    TripUpdate,
    Announcement,
    Notification
};
