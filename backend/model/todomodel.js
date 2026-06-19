const mongoose = require('mongoose');
const { Schema } = mongoose;

const todoSchema = new Schema({
  userId: {
    type: Schema.Types.ObjectId,
    ref: 'user',
    required: true,
  },
  title: {
    type: String,
    required: true,
  },
  date: {
    type: String,
    default: null,
  },
  time: {
    type: String,
    default: '',
  },
  dueDate: {
    type: String,
    default: null,
  },
  status: {
    type: String,
    enum: ['todo', 'in_progress', 'completed'],
    default: 'todo',
  },
    summaries: [
    {
      date: String,
      text: String,
    },
  ],
    


  completed: {
    type: Boolean,
    default: false, // ✅ True if user marks task done
  }
});

const Task = mongoose.model('tasks', todoSchema);
module.exports = Task;
