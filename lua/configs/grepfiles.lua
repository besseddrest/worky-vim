-- Live grep that returns a consolidated list: one entry per file that contains
-- at least one match (rg --files-with-matches), instead of one entry per match.
local M = {}

function M.pick()
  Snacks.picker.pick({
    source = "grep_files",
    title = "Grep (files with matches)",
    finder = function(opts, ctx)
      local search = ctx.filter.search
      if search == "" then
        return function() end
      end
      local pattern, pargs = Snacks.picker.util.parse(search)
      local args = {
        "--color=never",
        "--files-with-matches",
        "--smart-case",
        "--no-messages",
        "--glob=!.git",
      }
      vim.list_extend(args, pargs)
      args[#args + 1] = "--"
      args[#args + 1] = pattern
      local uv = vim.uv or vim.loop
      local cwd = vim.fs.normalize(opts and opts.cwd or uv.cwd() or ".")
      return require("snacks.picker.source.proc").proc(
        ctx:opts({
          notify = false,
          cmd = "rg",
          args = args,
          transform = function(item)
            item.cwd = cwd
            item.file = item.text
          end,
        }),
        ctx
      )
    end,
    format = "file",
    live = true,
    supports_live = true,
    regex = true,
    show_empty = true,
  })
end

return M
