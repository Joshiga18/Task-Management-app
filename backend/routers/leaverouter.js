const Router = require('express').Router();
const { router } = require('../app');
const leaveController = require('../controller/leavecontroller');

Router.post('/applyLeave', leaveController.applyLeave);
Router.get('/getAllLeaves', leaveController.getAllLeaves);
Router.put('/updateLeaveStatus/:id', leaveController.updateLeaveStatus);
Router.get('/user/:userId', leaveController.getLeavesByUser);     

module.exports = Router;