-- Highlight, in the active buffer, the lines changed by the commit that last
-- modified the current file. Self-contained: uses its own extmark namespace and
-- never touches gitsigns' base, so current-line blame keeps showing the real
-- author/date instead of "Not Committed Yet".

local M = {}

local ns = vim.api.nvim_create_namespace("lastcommit_hl")

-- Full-line highlight group. Links to the theme's diff-add colour by default;
-- override with vim.api.nvim_set_hl(0, "LastCommitLine", { ... }) if too strong.
vim.api.nvim_set_hl(0, "LastCommitLine", { link = "DiffAdd", default = true })

-- The git empty-tree hash, used as the base when the commit has no parent
-- (i.e. it is the file's very first commit).
local EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"

local function notify(msg, level)
	vim.notify(msg, level or vim.log.levels.WARN, { title = "last commit hl" })
end

function M.toggle()
	local buf = vim.api.nvim_get_current_buf()

	-- Already on -> clear and bail.
	if vim.b[buf].lastcommit_hl then
		vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
		vim.b[buf].lastcommit_hl = false
		return
	end

	local file = vim.api.nvim_buf_get_name(buf)
	if file == "" then
		notify("No file in buffer")
		return
	end
	local dir = vim.fn.fnamemodify(file, ":h")

	-- Most recent commit that touched THIS file.
	local sha = vim.fn.systemlist({ "git", "-C", dir, "log", "-n1", "--format=%H", "--", file })[1]
	if vim.v.shell_error ~= 0 or not sha or sha == "" then
		notify("File has no git history")
		return
	end

	-- Diff that commit against its parent (or the empty tree if it has none).
	local function diff(base)
		local out = vim.fn.systemlist({
			"git", "-C", dir, "diff", "--unified=0", base, sha, "--", file,
		})
		return out, vim.v.shell_error
	end

	local out, err = diff(sha .. "^")
	if err ~= 0 then
		out, err = diff(EMPTY_TREE) -- first commit: no parent
		if err ~= 0 then
			notify("Could not diff last commit")
			return
		end
	end

	-- Parse hunk headers "@@ -a,b +c,d @@": +c,d is the start line / count in the
	-- new (sha) version. Missing count means 1; a count of 0 is a pure deletion.
	local line_count = vim.api.nvim_buf_line_count(buf)
	local marked = 0
	for _, l in ipairs(out) do
		local start, count = l:match("^@@ %-[%d,]+ %+(%d+),?(%d*) @@")
		if start then
			start = tonumber(start)
			count = (count == "" or count == nil) and 1 or tonumber(count)
			for ln = start, start + count - 1 do
				if ln >= 1 and ln <= line_count then
					vim.api.nvim_buf_set_extmark(buf, ns, ln - 1, 0, {
						line_hl_group = "LastCommitLine",
					})
					marked = marked + 1
				end
			end
		end
	end

	if marked == 0 then
		notify("Last commit changed no lines present in this buffer", vim.log.levels.INFO)
		return
	end

	vim.b[buf].lastcommit_hl = true

	-- Tell the user which commit is highlighted.
	local desc = vim.fn.systemlist({ "git", "-C", dir, "log", "-n1", "--format=%h %s", sha })[1]
	if desc and desc ~= "" then
		notify(("Highlighting %s (%d lines)"):format(desc, marked), vim.log.levels.INFO)
	end
end

return M
