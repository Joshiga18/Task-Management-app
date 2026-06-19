const express = require("express");
const bodyParser = require("body-parser")
const UserRoute = require("./routers/userrouters");
const Adminroute = require('./routers/adminrouter')
const TodoRoute = require('./routers/todorouter');
const adminController = require('./controller/admincontroller');
const LeaveRoute = require('./routers/leaverouter');

const cors = require('cors');


const app = express();

app.use(bodyParser.json())
app.use(cors({
    origin:'*',
    credentials: true,
}));

console.log("Admin Route Type:", typeof Adminroute);
console.log("User Route Type:", typeof UserRoute);
console.log("Todo Route Type:", typeof TodoRoute);
console.log("🧩 addUserByAdmin Type:", typeof adminController.addUser);
console.log("leave route type:",typeof LeaveRoute);

app.use("/admin",Adminroute);
app.use("/user",UserRoute);
app.use("/tasks",TodoRoute);
app.use("/leave",LeaveRoute);


app.get('/tasks/:id', (req, res) => {
  const taskId = req.params.id;
  // fetch task using taskId
});






module.exports = app;