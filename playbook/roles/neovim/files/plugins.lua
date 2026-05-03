vim.pack.add({
  { src = 'https://github.com/nvim-lua/plenary.nvim' },
  { src = 'https://github.com/kyazdani42/nvim-web-devicons' },
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
  { src = 'https://github.com/nvimtools/none-ls-extras.nvim' },
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1') },
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  { src = 'https://github.com/nvim-telescope/telescope.nvim' },
  { src = 'https://github.com/folke/trouble.nvim' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects' },
  { src = 'https://github.com/ray-x/go.nvim' },
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
  { src = 'https://github.com/nvimtools/none-ls.nvim' },
  { src = 'https://github.com/luukvbaal/nnn.nvim' },
  { src = 'https://github.com/echasnovski/mini.nvim', version = 'stable' },
  { src = 'https://github.com/kylechui/nvim-surround', version = vim.version.range('*') },
  { src = 'https://github.com/lukas-reineke/indent-blankline.nvim', version = vim.version.range('*') },
  { src = 'https://github.com/tpope/vim-sleuth' },
}, { load = true })

require('blink.cmp').setup({
  keymap = {
    preset = "super-tab"
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 50,
    }
  }
})

local lsp_servers = {
  "ansiblels",
  "astro",
  "clangd",
  "dockerls",
  "gopls",
  "helm_ls",
  "pyright",
  "tailwindcss",
  "terraformls",
  "tilt_ls",
  "ts_ls",
  "yamlls",
}
vim.lsp.config('*', { capabilities = require("blink.cmp").get_lsp_capabilities() })
vim.lsp.enable(lsp_servers)

vim.g.catppuccin_flavour = "macchiato" -- latte, frappe, macchiato, mocha
require("catppuccin").setup({
  integrations = {
    blink_cmp = true
  }
})
vim.api.nvim_command("colorscheme catppuccin")

local telescope_actions = require('telescope.actions')
local telescope_actions_state = require('telescope.actions.state')
require('telescope').setup({})
builtin = require('telescope.builtin')

vim.api.nvim_set_keymap('n', '<leader>ff', "", {noremap = true, callback = builtin.find_files})
vim.api.nvim_set_keymap('n', '<leader>fg', "", {noremap = true, callback = builtin.live_grep})
vim.api.nvim_set_keymap('n', '<leader>fb', "", {noremap = true, callback = builtin.current_buffer_fuzzy_find})

vim.api.nvim_set_keymap('n', '<leader>fh', "", {noremap = true, callback = builtin.command_history})
vim.api.nvim_set_keymap('n', '<leader>fc', "", {noremap = true, callback = builtin.commands})
vim.api.nvim_set_keymap('n', '<leader>fr', "", {noremap = true, callback = builtin.lsp_references})
vim.api.nvim_set_keymap('n', '<leader>fd', "", {noremap = true, callback = builtin.lsp_definitions})
vim.api.nvim_set_keymap('n', '<leader>fi', "", {noremap = true, callback = builtin.lsp_implementations})
vim.api.nvim_set_keymap('n', '<leader>fo', "", {noremap = true, callback = builtin.oldfiles})

require("trouble").setup()
vim.api.nvim_set_keymap("n", "<leader>xx", "<cmd>Trouble<cr>", {silent = true, noremap = true})
vim.api.nvim_set_keymap("n", "<leader>xw", "<cmd>Trouble workspace_diagnostics<cr>", {silent = true, noremap = true})
vim.api.nvim_set_keymap("n", "<leader>xd", "<cmd>Trouble document_diagnostics<cr>", {silent = true, noremap = true})
vim.api.nvim_set_keymap("n", "<leader>xl", "<cmd>Trouble loclist<cr>", {silent = true, noremap = true})
vim.api.nvim_set_keymap("n", "<leader>xq", "<cmd>Trouble quickfix<cr>", {silent = true, noremap = true})

local parsers = {
  "bash",
  "c",
  "cmake",
  "cpp",
  "css",
  "diff",
  "dockerfile",
  "gitcommit",
  "go",
  "gotmpl",
  "hcl",
  "html",
  "javascript",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "scss",
  "sql",
  "terraform",
  "toml",
  "tsx",
  "typescript",
  "yaml",
}
local ts = require 'nvim-treesitter'
for _, parser in ipairs(parsers) do
  ts.install(parser)
end
-- Not every tree-sitter parser is the same as the file type detected
-- So the patterns need to be registered more cleverly
local patterns = {}
for _, parser in ipairs(parsers) do
    local parser_patterns = vim.treesitter.language.get_filetypes(parser)
    for _, pp in pairs(parser_patterns) do
        table.insert(patterns, pp)
    end
end
vim.api.nvim_create_autocmd('FileType', {
  pattern = patterns,
  callback = function()
      vim.treesitter.start()
  end,
})

local null_ls = require("null-ls")
null_ls.setup({
  sources = {
    null_ls.builtins.diagnostics.ansiblelint,
    require("none-ls.diagnostics.eslint"),
    null_ls.builtins.diagnostics.golangci_lint,
    null_ls.builtins.diagnostics.hadolint,
    null_ls.builtins.diagnostics.mypy,
    null_ls.builtins.diagnostics.pylint,
    null_ls.builtins.diagnostics.stylelint,
    null_ls.builtins.formatting.black,
    require("none-ls.formatting.eslint"),
    null_ls.builtins.formatting.gofmt,
    null_ls.builtins.formatting.goimports,
    null_ls.builtins.formatting.packer,
    null_ls.builtins.formatting.prettier,
    null_ls.builtins.formatting.stylelint,
    null_ls.builtins.formatting.terraform_fmt
  }
})
-- Format files on save.
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*.go,*.py,*.[jt]s,*.[jt]sx,*.css,*.s[ac]ss,*.json,*.yaml,*.yml,*.md,*.tf,*.hcl',
  callback = function()
    vim.lsp.buf.format({
      filter = function(client)
        return client.name == 'null-ls'
      end
    })
  end
})

require("nnn").setup()
vim.api.nvim_set_keymap("n", "<leader>nn", "<cmd>NnnPicker<cr>", {noremap = true})

require("mini.comment").setup()
require("mini.cursorword").setup({
  delay = 0
})
require("mini.pairs").setup()
require("mini.diff").setup({
  view = {
    style = "number"
  }
})

require("nvim-surround").setup()

require("ibl").setup({
  indent = {
    char = "▏"
  },
  scope = {
    enabled = false
  }
})
