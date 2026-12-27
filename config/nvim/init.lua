-- GLOBALS

vim.g.mapleader = ' '

-- OPTIONS

for o, v in pairs({
  -- status column
  number = true,
  relativenumber = true,
  signcolumn = 'yes',

  -- line wraping
  breakindent = true,
  linebreak = true,
  wrap = false,

  -- indenting
  smartindent = true,
  expandtab = true,
  tabstop = 2,
  shiftwidth = 0,

  -- searching
  ignorecase = true,
  infercase = true,
  smartcase = true,

  -- editing
  completeopt = 'menuone,noinsert,popup,fuzzy',
  confirm = true,
  cursorline = true,
  foldlevel = 99,
  showmode = false,
  shortmess = 'CFOSacou',
  laststatus = 3,
  scrolloff = 5,
  sidescrolloff = 5,
  undofile = true,

  -- whitespace
  list = true,
  listchars = 'nbsp:␣,tab:» ',

  -- spliting
  splitbelow = true,
  splitright = true,

  -- title
  title = true,
  titlestring = 'nvim %{expand("%:~:h")}',

  -- menus
  pumheight = 20,
  pummaxwidth = 60,
  pumborder = 'bold',
  winborder = 'bold',
}) do
  vim.o[o] = v
end

-- KEYMAPS

Set = function(lhs, rhs, opts, mode)
  mode = mode or 'n'
  if type(opts) == 'string' then
    opts = { desc = opts }
  end
  vim.keymap.set(mode, lhs, rhs, opts)
end

Set_l = function(suffix, rhs, opts, mode)
  Set('<Leader>' .. suffix, rhs, opts, mode)
end

Set('[P', '"+P', 'Put before cursor from clipboard')
Set(']P', '"+p', 'Put after cursor from clipboard')

Set('[p', 'P', 'Paste before cursor')
Set(']p', 'p', 'Paste after cursor')

Set('P', '[p', 'Paste before cursor with indent')
Set('p', ']p', 'Paste after cursor with indent')

Set('gP', '"+[p', 'Paste before cursor from clipboard with indent')
Set('gP', '"+p', 'Paste from clipboard', { 'x' })

Set('gp', '"+]p', 'Paste after cursor from clipboard with indent')
Set('gp', '"+p', 'Paste from clipboard', { 'x' })

Set('gy', '"+y', 'Yank to clipboard', { 'n', 'x' })

Set('gY', '"+y$', 'Yank till EOL to clipboard')
Set('gY', '"+y', 'Yank to clipboard', { 'x' })

Set(']W', '<C-w>b', 'Go to last window')
Set('[W', '<C-w>t', 'Go to first window')

Set(']w', '<C-w>w', 'Go to next window')
Set('[w', '<C-w>W', 'Go to previous window')

Set('j', [[v:count == 0 ? 'gj' : 'j']], { expr = true }, { 'n', 'x' })
Set('k', [[v:count == 0 ? 'gk' : 'k']], { expr = true }, { 'n', 'x' })

Set('grD', vim.lsp.buf.declaration, 'vim.lsp.buf.declaration()')
Set('grd', vim.lsp.buf.definition, 'vim.lsp.buf.definition()')

Set_l('bd', '<Cmd>bdelete<CR>', 'Delete')
Set_l('bw', '<Cmd>bwipeout<CR>', 'Wipeout')

Set_l('Dl', vim.diagnostic.setloclist, 'Set diagnostics location list')
Set_l('Dq', vim.diagnostic.setqflist, 'Set diagnostics quickfix list')

-- AUTOCMDS

Augroup = function(name)
  vim.api.nvim_create_augroup(name, {})
end
Autocmd = vim.api.nvim_create_autocmd


Autocmd({ 'TextYankPost', 'TextPutPost'}, {
  desc = 'Highlight when yanking text',
  group = Augroup('hl'),
  callback = function()
    vim.hl.hl_op({ timeout = 300 })
  end,
})

-- DIAGNOSTICS

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = true,
})

-- PLUGINS

Gh = function(repo)
  local url = 'https://github.com/'
  if type(repo) == 'string' then
    repo = url .. repo
  else
    repo.src = url .. repo.src
  end
  vim.pack.add({ repo })
end

Gh('nvim-mini/mini.nvim')

local safely = require('mini.misc').safely
Now = function(fn)
  safely('now', fn)
end
Later = function(fn)
  safely('later', fn)
end
Args_load = vim.fn.argc(-1) > 0 and Now or Later

require('mini')
require('plugins')
