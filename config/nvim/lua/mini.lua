-- [ MINI MODULES ]
-- TODO: Setup snippets and keymaps to mimic native

Now(function()
  local icons = require('mini.icons')
  icons.setup()

  Later(icons.tweak_lsp_kind)
end)

Now(function()
  require('mini.notify').setup()
end)

Now(function()
  local sessions = require('mini.sessions')
  sessions.setup()

  Set_l('sq', '<Cmd>detach<CR>', 'Quit (Detach)')
  Set_l('sc', '<Cmd>connect<CR>', 'Connect (Reattach)')
  Set_l('sd', function()
    sessions.select('delete')
  end, 'Delete')
  Set_l('sr', function()
    sessions.select('read')
  end, 'Read')
  Set_l('sW', function()
    sessions.write(vim.fn.input('Session name: '))
  end, 'Write new')
  Set_l('sw', sessions.write, 'Write')
end)

Now(function()
  require('mini.starter').setup()
end)

Now(function()
  require('mini.statusline').setup()
end)

Now(function()
  require('mini.tabline').setup()
end)

Args_load(function()
  local completion = require('mini.completion')
  completion.setup()

  require('mini.completion').setup({
    lsp_completion = {
      source_func = 'omnifunc',
      auto_setup = false,
      process_items = function(items, base)
        return completion.default_process_items(items, base, {
          kind_priority = { Text = -1, Snippet = 99 }
        })
      end,
    },
  })

  Autocmd('LspAttach', {
    desc = "Set up LSP completion on LspAttach",
    group = Augroup('MiniCompletion Lsp Setup'),
    callback = function(ev)
      vim.bo[ev.buf].omnifunc = 'v:lua.MiniCompletion.completefunc_lsp'
    end,
  })

  vim.lsp.config('*', { capabilities = completion.get_lsp_capabilities() })
end)

Args_load(function()
  local files = require('mini.files')
  files.setup({
    mappings = {
      close = '',
      reveal_cwd = '1-',

      go_in = 'gf',
      go_in_plus = '<CR>',
      go_out = '-',
      go_out_plus = '',
    },
  })

  Autocmd('User', {
    desc = 'Set MiniFiles bookmarks',
    group = Augroup('MiniFiles bookmarks'),
    pattern = 'MiniFilesExplorerOpen',
    callback = function()
      local mark = function(id, path, desc)
        files.set_bookmark(id, path, { desc = desc })
      end
      mark('c', vim.fn.getcwd, 'Current Working Directory')
      mark('d', '~/dotfiles', 'Dotfiles')
      mark('p', '~/Projects', 'Projects')
      mark('~', '~', 'Home')
    end,
  })

  Autocmd('User', {
    desc = 'Set MiniFiles keymaps',
    group = Augroup('MiniFiles keymaps'),
    pattern = 'MiniFilesBufferCreate',
    callback = function(ev)
      local buf = ev.data.buf_id

      local handle_path = function(fn)
        local entry = files.get_fs_entry()
        if not entry then
          return vim.notify("Cannot yank 'FS entry': No such file or directory", vim.log.levels.ERROR)
        end
        return fn(entry.path)
      end

      Set('gx', function()
        handle_path(function(path)
          vim.ui.open(path)
        end)
      end, { buffer = buf, desc = 'Open filepath under cursor with system handler' })
      Set('gy', function()
        handle_path(function(path)
          vim.fn.setreg(vim.v.register, path)
        end)
      end, { buffer = buf, desc = 'Yank filesystem entry to register' })
    end,
  })

  Set_l('fO', files.open, 'Open')
  Set_l('fo', function()
    files.open(vim.api.nvim_buf_get_name(0))
  end, 'Open to buffer')
end)

Args_load(function()
  local misc = require('mini.misc')
  misc.setup()
  misc.setup_auto_root()
  misc.setup_restore_cursor()
  misc.setup_termbg_sync()

  Set_l('mr', misc.resize_window, 'Resize window')
  Set_l('mz', misc.zoom, 'Zoom')
end)

Args_load(function()
  require('mini.pick').setup()

  Set_l('pb', '<Cmd>Pick buffers<CR>', 'Buffers')
  Set_l('pf', '<Cmd>Pick files<CR>', 'Files')
  Set_l('pg', '<Cmd>Pick grep_live<CR>', 'Grep')
  Set_l('ph', '<Cmd>Pick help<CR>', 'Help')
  Set_l('pr', '<Cmd>Pick resume<CR>', 'Resume')

  -- Extra Pickers
  Set_l('pB', '<Cmd>Pick buf_lines<CR>', 'Buffer Lines')
  Set_l('pC', '<Cmd>Pick commands<CR>', 'Commands')
  Set_l('pc', '<Cmd>Pick colorschemes<CR>', 'Color Schemes')
  Set_l('pd', '<Cmd>Pick diagnostic<CR>', 'Diagnostics')
  Set_l('pe', '<Cmd>Pick explorer<CR>', 'Explorer')
  Set_l('pGb', '<Cmd>Pick git_branches<CR>', 'Branches')
  Set_l('pGc', '<Cmd>Pick git_commits<CR>', 'Commits')
  Set_l('pGft', '<Cmd>Pick git_files scope="tracked"<CR>', 'Tracked')
  Set_l('pGfm', '<Cmd>Pick git_files scope="modified"<CR>', 'Modified')
  Set_l('pGfu', '<Cmd>Pick git_files scope="untracked"<CR>', 'Untracked')
  Set_l('pGfi', '<Cmd>Pick git_files scope="ignored"<CR>', 'Ignored')
  Set_l('pGfd', '<Cmd>Pick git_files scope="deleted"<CR>', 'Deleted')
  Set_l('pGhu', '<Cmd>Pick git_hunks scope="unstaged"<CR>', 'Unstaged')
  Set_l('pGhs', '<Cmd>Pick git_hunks scope="staged"<CR>', 'Staged')
  Set_l('pk', '<Cmd>Pick keymaps<CR>', 'Keymaps')
  Set_l('plc', '<Cmd>Pick list scope="change"<CR>', 'Change')
  Set_l('plj', '<Cmd>Pick list scope="jump"<CR>', 'Jump')
  Set_l('pll', '<Cmd>Pick list scope="location"<CR>', 'Location')
  Set_l('plq', '<Cmd>Pick list scope="quickfix"<CR>', 'Quickfix')
  Set_l('pLd', '<Cmd>Pick lsp scope="document_symbol"<CR>', 'Document symbols')
  Set_l('pLw', '<Cmd>Pick lsp scope="workspace_symbol_live"<CR>', 'Workspace symbols live')
  Set_l('pM', '<Cmd>Pick manpages<CR>', 'Man Pages')
  Set_l('pm', '<Cmd>Pick marks<CR>', 'Marks')
  Set_l('pO', '<Cmd>Pick options<CR>', 'Options')
  Set_l('po', '<Cmd>Pick oldfiles<CR>', 'Old Files')
  Set_l('pR', '<Cmd>Pick registers<CR>', 'Registers')
  Set_l('pt', '<Cmd>Pick treesitter<CR>', 'Tree-sitter')
  Set_l('p/', '<Cmd>Pick history scope="/"<CR>', 'Search History')
  Set_l('p:', '<Cmd>Pick history scope=":"<CR>', 'Command History')
end)

Args_load(function()
  require('mini.statuscolumn').setup()
end)

Later(function()
  require('mini.extra').setup()
end)

Later(function()
  local spec = MiniExtra.gen_ai_spec
  require('mini.ai').setup({
    custom_textobjects = {
      B = spec.buffer(),
      D = spec.diagnostic(),
      I = spec.indent(),
      l = spec.line(),
      N = spec.number(),
    },
  })
end)

Later(function()
  require('mini.align').setup()
end)

Later(function()
  local clue = require('mini.clue')
  local clues = clue.gen_clues
  clue.setup({
    clues = {
      { mode = 'n', keys = '<Leader>b', desc = 'Buffer' },
      { mode = 'n', keys = '<Leader>D', desc = 'Diagnostics' },
      { mode = 'n', keys = '<Leader>d', desc = 'MiniDiagnostics' },
      { mode = 'n', keys = '<Leader>f', desc = 'MiniFiles' },
      { mode = 'n', keys = '<Leader>M', desc = 'MiniMap' },
      { mode = 'n', keys = '<Leader>m', desc = 'MiniMisc' },
      { mode = 'n', keys = '<Leader>p', desc = 'MiniPick' },
      { mode = 'n', keys = '<Leader>pG', desc = 'Git' },
      { mode = 'n', keys = '<Leader>pGf', desc = 'Files' },
      { mode = 'n', keys = '<Leader>pGh', desc = 'Hunks' },
      { mode = 'n', keys = '<Leader>pL', desc = 'List' },
      { mode = 'n', keys = '<Leader>pl', desc = 'LSP' },
      { mode = 'n', keys = '<Leader>s', desc = 'MiniSessions' },
      { mode = 'n', keys = '<Leader>t', desc = 'MiniTrailspace' },
      { mode = 'n', keys = '<Leader>v', desc = 'MiniVisits' },
      clues.builtin_completion(),
      clues.g(),
      { mode = { 'n', 'x' }, keys = 'go', desc = '+Operators' },
      clues.marks(),
      clues.registers({ show_contents = true }),
      clues.square_brackets(),
      clues.windows({ submode_resize = true }),
      clues.z(),
    },
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' },

      { mode = 'i', keys = '<C-x>' },

      { mode = { 'n', 'x' }, keys = 'g' },

      { mode = { 'n', 'x' }, keys = "'" },
      { mode = { 'n', 'x' }, keys = '`' },

      { mode = { 'n', 'x' }, keys = '"' },
      { mode = { 'i', 'c' }, keys = '<C-r>' },

      { mode = { 'n', 'x' }, keys = '[' },
      { mode = { 'n', 'x' }, keys = ']' },

      { mode = 'n', keys = '<C-w>' },

      { mode = { 'n', 'x' }, keys = 'z' },

      { mode = { 'n', 'x' }, keys = 's' },
    },
    window = {
      delay = 300,
      config = { width = 50 },
    },
  })
end)

Later(function()
  require('mini.cmdline').setup()
end)

Later(function()
  require('mini.cursorword').setup()
end)

Later(function()
  local diff = require('mini.diff')
  diff.setup()

  Set_l('d', diff.toggle_overlay, 'MiniDiff toggle overlay')
end)

Later(function()
  local git = require('mini.git')
  git.setup()

  Autocmd('FileType', {
    desc = 'Enable folding in git diffs',
    group = Augroup('git'),
    pattern = { 'git', 'diff' },
    callback = function()
      vim.wo[0][0].foldmethod = 'expr'
      vim.wo[0][0].foldexpr = 'v:lua.MiniGit.diff_foldexpr()'

      local undo_cmd = 'setlocal foldmethod< foldexpr<'
      if vim.b.undo_ftplugin then
        vim.b.undo_ftplugin = vim.b.undo_ftplugin .. ' | ' .. undo_cmd
      else
        vim.b.undo_ftplugin = undo_cmd
      end
    end,
  })

  Set_l('g', git.show_at_cursor, 'MiniGit show at cursor', { 'n', 'x' })
end)

Later(function()
  require('mini.indentscope').setup()
end)

Later(function()
  require('mini.input').setup()
end)

Later(function()
  require('mini.jump2d').setup()
end)

Later(function()
  local map = require('mini.map')
  local integration = map.gen_integration
  map.setup({
    symbols = { encode = map.gen_encode_symbols.dot('4x2') },
    integrations = {
      integration.builtin_search(),
      integration.diff(),
      integration.diagnostic(),
    },
  })

  for _, lhs in ipairs({ 'n', 'N', '*', '#' }) do
    local rhs = lhs .. 'zv<Cmd>lua MiniMap.refresh({}, { lines = false, scrollbar = false })<CR>'
    Set(lhs, rhs)
  end

  Set_l('Mf', map.toggle_focus, 'Toggle focus')
  Set_l('Mr', map.refresh, 'Refresh')
  Set_l('Ms', map.toggle_side, 'Toggle side')
  Set_l('Mt', map.toggle, 'Toggle')
end)

Later(function()
  require('mini.move').setup()
end)

Later(function()
  require('mini.operators').setup({
    evaluate = { prefix = 'go=' },
    exchange = { prefix = 'gox' },
    multiply = { prefix = 'gom' },
    replace = { prefix = 'gor' },
    sort = { prefix = 'gos' },
  })
end)

Later(function()
  require('mini.pairs').setup()
end)

Later(function()
  require('mini.splitjoin').setup()
end)

Later(function()
  require('mini.surround').setup()
end)

Later(function()
  local trailspace = require('mini.trailspace')
  trailspace.setup()

  Set_l('tt', trailspace.trim, 'Trim')
  Set_l('tT', trailspace.trim_last_lines, 'Trim last lines')
end)

Later(function()
  local visits = require('mini.visits')
  require('mini.visits').setup()

  local frecency = { sort = visits.gen_sort.default({ recency_weight = 0.5 }) }

  -- TODO: Redo maps
  Set_l('va', visits.add_label, 'Add label')
  Set_l('vr', visits.remove_label, 'Remove label')
  Set_l('vS', function()
    visits.select_label('', nil, frecency)
  end, 'Select label')
  Set_l('vs', function()
    visits.select_path(nil, frecency)
  end, 'Select path')
end)
