const userModel = require('../model/usermodel');
const jwt = require('jsonwebtoken');

class UserService {
  // ✅ Registration removed since user shouldn't self-register

  static async checkUser(phone, password) {
    try {
      const user = await userModel.findOne({ phone });
      if (!user) {
        throw new Error('User not found');
      }

      const isMatch = await user.comparePassword(password);
      if (!isMatch) {
        throw new Error('Invalid password');
      }

      return user;
    } catch (error) {
      throw error;
    }
  }

  static async generateToken(tokenData, secretKey, jwt_expire) {
    return jwt.sign(tokenData, secretKey, { expiresIn: jwt_expire });
  }
}

module.exports = UserService;
