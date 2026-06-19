const TodoServices = require('../services/todoservices');
const taskModel = require('../model/todomodel');


exports.addTask = async (req, res) => {
  try {
    const { userId, title, date, dueDate, time } = req.body;
    const newTask = new taskModel({ userId, title, date, dueDate, time });
    await newTask.save();

    res.status(200).json({ status: true, message: 'Task added', data: newTask });
  } catch (error) {
    res.status(400).json({ status: false, message: 'Task add failed', error: error.message });
  }
};

exports.getAllTasks = async (req, res) => {
  try {
    const tasks = await taskModel.find().populate('userId', 'name'); // 👈 get user name
    res.status(200).json({ status: true, tasks });
  } catch (error) {
    res.status(500).json({ status: false, message: error.message });
  }
};


exports.getTasksByUser = async (req, res) => {
  try {
    const userId = req.params.userId;
    const tasks = await taskModel.find({ userId });

    res.status(200).json({ status: true, tasks });
  } catch (error) {
    res.status(400).json({ status: false, error: error.message });
  }
};
exports.createTodo = async(req, res, next)=>{
    try{
        const {userId,title,date,time,summaries,completed,status} = req.body;
        let tasks = await TodoServices.createTodo(userId,title,date,time,summaries,completed,status);
        res.json({status:true,success:tasks});
        }

    catch(error){
    console.log(error);
        }
}

exports.getTodoList = async(req, res, next)=>{
    try{
        const {userId} = req.body;
        let tasks = await TodoServices.getTodoList(userId);
        res.json({status:true,success:tasks});
        }

    catch(error){
    console.log(error);
        }
}


exports.deleteTodo = async(req, res)=>{
    try{
        const {id} = req.body;
        let deletedItem = await TodoServices.deleteTodo(id);
        res.json({status:true,success:deletedItem});
        }

    catch(error){
    console.log(error);
        }
}

exports.updateTodo = async (req, res) => {
  try {
    const { id, title, summaries, completed, status } = req.body;

    if (!id) {
      return res.status(400).json({ status: false, error: "Task ID is required" });
    }

    const updateFields = {};
    if (title !== undefined) updateFields.title = title;
    if (summaries !== undefined) updateFields.summaries = summaries;
    if (completed !== undefined) updateFields.completed = completed;
    if (status !== undefined) updateFields.status = status;

    const updatedItem = await TodoServices.updateTodo(id,updateFields);

    if (!updatedItem) {
      return res.status(404).json({ status: false, error: "Task not found" });
    }

    res.json({ status: true, success: updatedItem });
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: false, error: "Failed to update task" });
  }
};



// POST /tasks/addSummary
exports.addSummary = async (req, res) => {
  const { id, summary, date, status, completed } = req.body;

  if (!summary || !date) {
    return res.status(400).json({ message: "Summary and date required" });
  }

  try {
    const updatedTask = await Task.findByIdAndUpdate(
      id,
      {
        $push: {
          summaries: { text: summary, date: date },
        },
    $set: {
  status: completed ? 'completed' : 'in_progress',
  completed,
}

      },
      { new: true }
    );

    if (!updatedTask) {
      return res.status(404).json({ message: "Task not found" });
    }

    res.status(200).json(updatedTask);
  } catch (err) {
    res.status(500).json({ message: "Error updating task", error: err });
  }
};



exports.getTaskById = async (req, res) => {
  try {
    const task = await taskModel.findById(req.params.id);
    if (!task) {
      return res.status(404).json({ message: "Task not found" });
    }
    res.status(200).json(task);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};
