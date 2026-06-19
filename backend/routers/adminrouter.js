const router = require('express').Router();

const adminController = require('../controller/admincontroller');


router.post('/registration',adminController.register);
router.post('/login',adminController.login);

router.post('/add-User',adminController.addUser);
router.get('/allusers',adminController.getAllUsers);
router.post('/update',adminController.update);
// routes/admin.js
router.get('/users-with-tasks', adminController.getUsersWithTaskStats);




module.exports= router;