local M = {
	opts = {
		dir_name = "tasks",
		match_header = "TODO:",
	},
}

function TasksHuid()
	return os.date("%Y%m%d-%H%M%S")
end

function TasksDatabase()
	local cwd = vim.fn.getcwd(-1, 0)
	while true do
		local db_dir = vim.fs.joinpath(cwd, M.opts.dir_name)
		if vim.fn.isdirectory(db_dir) == 1 then
			return db_dir
		end
		local parent = vim.fs.dirname(cwd)
		if cwd == parent then
			break
		else
			cwd = parent
		end
	end
end

function M.TasksCreate()
	local line = vim.api.nvim_get_current_line()
	local pattern = "(.-)" .. M.opts.match_header .. "(.*)"
	local prefix, suffix
	for a, b in string.gmatch(line, pattern) do
		prefix = vim.trim(a)
		suffix = vim.trim(b)
	end
	local db_path = TasksDatabase()
	if not db_path then
		print("Failed to find db path")
		return
	end
	local huid = TasksHuid()
	local task_path = vim.fs.joinpath(db_path, huid)
	if vim.fn.isdirectory(task_path) == true then
		print(string.format("Task path %s already exists. Try again later", huid))
		return
	end
	vim.api.nvim_set_current_line(string.format("%s TASK(%s): %s", prefix, huid, suffix))
	vim.fn.mkdir(task_path)
	local task_file = vim.fs.joinpath(task_path, "TASK.md")
	local task_contents = { string.format("# %s", suffix), "", "- STATUS: OPEN", "- PRIORITY: 50", "" }
	vim.fn.writefile(task_contents, task_file)
	M.TasksOpen(huid)
end

function M.TasksOpen(huid)
	local db_path = TasksDatabase()
	if not db_path then
		print("Failed to find db path")
		return
	end

	if not huid then
		huid = vim.fn.expand("<cword>")
	end

	local task_file = vim.fs.joinpath(db_path, huid, "TASK.md")
	if vim.fn.exists(task_file) == false then
		print(string.format("Task %s was not found", huid))
		return
	end
	vim.api.nvim_command(string.format("split %s", task_file))
end

function M.setup(opts)
	vim.api.nvim_create_user_command("TasksCreate", M.TasksCreate, {})
	vim.api.nvim_create_user_command("TasksOpen", M.TasksOpen, {})

	if opts.dir_name then
		M.opts.dir_name = opts.dir_name
	end
	if opts.match_header then
		M.opts.match_header = opts.match_header
	end
end

return M
