const leaveModel = require('../model/leavemodel');

class LeaveServices {
  // Apply for leave
  static async applyLeave(userId, name, date, reason) {
    const leave = new leaveModel({
      userId,
      name,
      date,
      reason,
    });
    return await leave.save();
  }

  // Get all leave requests (for admin)
static async getAllLeaves() {
    return await leaveModel.find(); // You can add filters like userId later
  }

  // Update leave status (Approved / Rejected)
  static async updateLeaveStatus(id, status) {
    return await leaveModel.findByIdAndUpdate(
      id,
      { status },
      { new: true }
    );
  }

  // Get leave by user ID (optional - for user to view their own leaves)
  static async getLeavesByUser(userId) {
    return await leaveModel.find({ userId }).sort({ createdAt: -1 });
  }

  // Delete leave request (optional)
  static async deleteLeave(id) {
    return await leaveModel.findByIdAndDelete(id);
  }
}

module.exports = LeaveServices;
