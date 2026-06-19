
const AdminService = require('../services/adminservices');
const userModel = require('../model/usermodel');
const todomodel = require('../model/todomodel');

exports.register = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    const successRes = await AdminService.registeradmin(email, password);
    res.json({
      status: true,
      success: 'admin registered successfully',
      data: successRes, 
    });
  } catch (error) {
    console.log(error);
    res.status(500).json({
      status: false,
      message: 'Registration failed',
      error: error.message,
    });
  }
};


exports.update = async (req, res) => {
  try {
    const { id, name, email, phone } = req.body;

    const updatedUser = await userModel.findByIdAndUpdate(
      id,
      { name, email, phone },
      { new: true }
    );

    res.status(200).json({
      status: true,
      message: 'User updated successfully',
      data: updatedUser,
    });
  } catch (error) {
    res.status(500).json({
      status: false,
      message: 'Update failed',
      error: error.message,
    });
  }
};


exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    const user = await AdminService.checkadmin(email, password); // ✅ FIXED: await + pass both values

    let tokenData = { _id: user._id, email: user.email };
    const token = await AdminService.generateToken(tokenData, "secretKey", '1h');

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


exports.addUser = async(req, res)=> {
  try{
    const {name,email,phone,password} = req.body;
    const newUser = new userModel({name,email,phone,password});
    const savedUser = await newUser.save();

    res.status(200).json({
      status: true,
      message: 'User added successfully',
      data: savedUser,
    });
  }catch(error){
     console.error(error);
    res.status(400).json({
      status: false,
      message: 'User creation failed',
      error: error.message,
    });

  }
};



 

exports.getAllUsers = async (req, res) => {
  try {
    const users = await userModel.find({}, '_id name'); // fetch only _id and name
    res.status(200).json({
      status: true,
      users,
    });
  } catch (error) {
    res.status(500).json({
      status: false,
      message: 'Failed to fetch users',
      error: error.message,
    });
  }
};


exports.getUsersWithTaskStats = async (req, res) => {
  try {
    const users = await userModel.find(); // Fetch all users

    const results = await Promise.all(users.map(async (user) => {
      const tasks = await todomodel.find({ userId: user._id });
      const completedCount = tasks.filter(t => t.status === 'completed').length;

      return {
        _id: user._id,
        name: user.name,
        email: user.email,
        totalTasks: tasks.length,
        completedTasks: completedCount,
      };
    }));

    res.status(200).json(results);
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
};

  

