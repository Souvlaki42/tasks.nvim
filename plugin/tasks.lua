local tasks = require("tasks")

vim.api.nvim_create_user_command("TasksCreate", tasks.TasksCreate, {})
vim.api.nvim_create_user_command("TasksOpen", tasks.TasksOpen, { nargs = "?" })
