const mongoose = require('mongoose');
const { Schema } = mongoose;


const leaveSchema = new Schema({
    userId:{
        type: Schema.Types.ObjectId,
        ref: 'user',
        required:true,
    },
    name: { type: String, required: true },
  date: { type: String, required: true },
  reason: { type: String, required: true },
  status: { type: String, default: 'Pending' },

})

module.exports = mongoose.model('Leave', leaveSchema);