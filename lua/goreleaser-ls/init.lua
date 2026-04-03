local M = {}

local default_config = {
  cmd = { "goreleaser-ls" },
  filetypes = { "yaml" },
  root_markers = {
    ".goreleaser.yml",
    ".goreleaser.yaml",
    "goreleaser.yml",
    "goreleaser.yaml",
  },
}

local goreleaser_patterns = {
  "%.goreleaser%.yml$",
  "%.goreleaser%.yaml$",
  "goreleaser%.yml$",
  "goreleaser%.yaml$",
}

local function is_goreleaser_file(bufname)
  for _, pattern in ipairs(goreleaser_patterns) do
    if bufname:match(pattern) then
      return true
    end
  end
  return false
end

function M.setup(opts)
  opts = vim.tbl_deep_extend("force", default_config, opts or {})

  vim.api.nvim_create_autocmd("FileType", {
    pattern = "yaml",
    group = vim.api.nvim_create_augroup("goreleaser-ls", { clear = true }),
    callback = function(ev)
      local bufname = vim.api.nvim_buf_get_name(ev.buf)
      if not is_goreleaser_file(bufname) then
        return
      end

      local root = vim.fs.root(ev.buf, opts.root_markers)
      if not root then
        root = vim.fn.fnamemodify(bufname, ":h")
      end

      vim.lsp.start({
        name = "goreleaser-ls",
        cmd = opts.cmd,
        root_dir = root,
      }, {
        bufnr = ev.buf,
      })
    end,
  })
end

return M
