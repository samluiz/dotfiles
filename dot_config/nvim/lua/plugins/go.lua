return {
  {
    "ray-x/go.nvim",
    dependencies = {
      "ray-x/guihua.lua",
      "neovim/nvim-lspconfig",
      "nvim-treesitter/nvim-treesitter",
    },
    ft = { "go", "gomod" },
    opts = {
      lsp_cfg = false,
      lsp_gofumpt = true,
      dap_debug = true,
      test_runner = "go",
      run_in_floaterm = true,
    },
    config = function(_, opts)
      require("go").setup(opts)
    end,
  },
}
