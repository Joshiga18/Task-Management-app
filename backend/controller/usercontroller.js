
const UserService = require('../services/userservices');




exports.login = async (req, res, next) => {
  try {
    const { phone, password } = req.body;

    const user = await UserService.checkUser(phone, password); // ✅ FIXED: await + pass both values

    let tokenData = { _id: user._id, phone: user.phone };
    const token = await UserService.generateToken(tokenData, "secretKey", '1h');

    res.status(200).json({
      status: true,
      token: token,
      message: 'Login successful',
    });

  } catch (error) {
    console.log(error);
    res.status(401).json({
      status: false,
      message: 'Login failed',
      error: error.message,
    });
  }
};

  

