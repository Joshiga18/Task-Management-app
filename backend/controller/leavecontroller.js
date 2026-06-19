const LeaveServices = require('../services/leaveservices');

// Apply Leave
exports.applyLeave = async (req, res) => {
  try {
    const { userId, name, date, reason } = req.body;

    if (!userId || !name || !date || !reason) {
      return res.status(400).json({ message: 'All fields are required.' });
    }

    const leave = await LeaveServices.applyLeave(userId, name, date, reason);

    res.status(200).json({
      status: true,
      message: 'Leave applied successfully.',
      data: leave,
    });
  } catch (error) {
    res.status(500).json({
      status: false,
      message: 'Leave application failed.',
      error: error.message,
    });
  }
};

// Get all leaves
exports.getAllLeaves = async (req, res) => {
  try {
    const leaves = await LeaveServices.getAllLeaves();
    res.status(200).json(leaves);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching leaves', error: error.message });
  }
};

// Update status
exports.updateLeaveStatus = async (req, res) => {
  const { id, status } = req.body;

  if (!id || !['Approved', 'Rejected'].includes(status)) {
    return res.status(400).json({ message: 'Invalid leave ID or status.' });
  }

  try {
    const updatedLeave = await LeaveServices.updateLeaveStatus(id, status);

    if (!updatedLeave) {
      return res.status(404).json({ message: 'Leave not found.' });
    }

    res.status(200).json({
      message: 'Leave status updated.',
      data: updatedLeave,
    });
  } catch (error) {
    res.status(500).json({ message: 'Update failed.', error: error.message });
  }
};


// leaveController.js
exports.getLeavesByUser = async (req, res) => {
  const { userId } = req.params;

  if (!userId) {
    return res.status(400).json({ message: 'User ID is required.' });
  }

  try {
    const leaves = await LeaveServices.getLeavesByUser(userId);
    res.status(200).json(leaves);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching leaves.', error: error.message });
  }
};
