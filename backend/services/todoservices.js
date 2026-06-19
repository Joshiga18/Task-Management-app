const { deleteTodo } = require('../controller/todocontroller');
const todoModel = require('../model/todomodel');

class TodoServices{
    static async createTodo(userId,title,date,time,summaries,completed,status){
        const createTodo= new todoModel({userId,title,date,time,summaries,completed,status});
        return await createTodo.save();
    }

    static async getTodoList(userId){
        const todoData= await todoModel.find({userId});
        return todoData;
    }

     static async deleteTodo(id){
          console.log("Backend received ID:", id);
        const deletedItem= await todoModel.findByIdAndDelete({_id:id});
      

        return deletedItem;
    }
    
   static async updateTodo(id, updateFields) {
  const updated = await todoModel.findByIdAndUpdate(
    { _id: id },          // filter
    updateFields,         // ✅ pass the object directly
    { new: true }         // returns the updated document
  );
  return updated;
}
  static async findById(id) {
        return await todoModel.findById(id);
    }

}

module.exports = TodoServices;