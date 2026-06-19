const app = require("./app");
const db = require('./config/db')
const UserModel = require('./model/usermodel');
const todoModel = require('./model/todomodel');
const adminmodel = require('./model/adminmodel');

const port = 3000;

app.listen(port,()=>{
    console.log(`Server Listening on Port http://localhost:${port}`);
})