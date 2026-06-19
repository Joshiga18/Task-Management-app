const router = require('express').Router();
const todoController = require('../controller/todocontroller');

router.post('/storeTodo',todoController.createTodo);

router.post('/getTodoList',todoController.getTodoList);

router.post('/deleteTodo',todoController.deleteTodo);
router.post('/updateTodo',todoController.updateTodo);

router.post('/add', todoController.addTask);
router.get('/user/:userId', todoController.getTasksByUser);

router.get('/alltasks',todoController.getAllTasks);

router.post('/:taskId/add-summary', todoController.addSummary);
router.get('/:id', todoController.getTaskById);


module.exports= router;