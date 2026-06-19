const AdminModel = require('../model/adminmodel'); // 👈 use correct admin model path
const jwt = require('jsonwebtoken');

class AdminService {
  static async registeradmin(email, password) {
    try {
      const createAdmin = new AdminModel({ email, password });
      return await createAdmin.save();
    } catch (err) {
      throw err;
    }
  }

  static async checkadmin(email, password) {
    try {
      const admin = await AdminModel.findOne({ email });
      if (!admin) {
        throw new Error('Admin not found');
      }

      const isMatch = await admin.comparePassword(password);
      if (!isMatch) {
        throw new Error('Invalid password');
      }

      return admin;
    } catch (error) {
      throw error;
    }
  }

  static async generateToken(tokenData, secretKey, jwt_expire) {
    return jwt.sign(tokenData, secretKey, { expiresIn: jwt_expire });
  }
}

module.exports = AdminService;
