-- [ MISC PLUGINS ]

Now(function()
  Gh('folke/tokyonight.nvim')

  vim.cmd.colorscheme('tokyonight-night')
end)

Args_load(function()
  Gh('mason-org/mason.nvim')
  Gh('mason-org/mason-lspconfig.nvim')

  require('mason').setup()
  require('mason-lspconfig').setup({
    ensure_installed = { 'lua_ls', 'ty' }
  })
end)

Args_load(function()
  Gh('neovim/nvim-lspconfig')

  vim.lsp.enable('gdscript')
end)

Args_load(function()
  Autocmd('PackChanged', {
    desc = 'Update Nvim Treesitter',
    group = Augroup('nvim-treesitter'),
    callback = function(ev)
      if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
        if not ev.data.active then
          vim.cmd.packadd('nvim-treesitter')
        end
        vim.cmd.TSUpdate()
      end
    end,
  })
  Gh('nvim-treesitter/nvim-treesitter')

  local langs = { 'gdscript', 'markdown', 'python', 'c_sharp', 'lua' }
  require('nvim-treesitter').install(langs)

  vim.cmd.packadd('nvim-treesitter')
  local ft = {}
  for _, lang in ipairs(langs) do
    vim.list_extend(ft, vim.treesitter.language.get_filetypes(lang))
  end

  Autocmd('FileType', {
    desc = 'Enable Nvim Treesitter',
    group = Augroup('nvim-treesitter'),
    pattern = ft,
    callback = function(ev)
      -- highlighting
      vim.treesitter.start()

      -- folds
      vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      vim.wo[0][0].foldmethod = 'expr'

      -- indents
      local lang = vim.treesitter.language.get_lang(ev.match)
      if lang and vim.treesitter.query.get(lang, 'indents') then
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })
end)
