-- lua/plugins/conform.lua
return {
  "stevearc/conform.nvim",
  event = { "BufReadPre", "BufNewFile" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>cf",
      function()
        -- Set the timeout to be 5 seconds for large files
        require("conform").format({ async = false, lsp_fallback = true, timeout_ms = 5000 })
      end,
      desc = "Format file",
    },
  },
  opts = {
    notify_on_error = false,

    formatters = {
      mdtablefill = {
        command = "awk",
        args = {
          "-F|",
          -- header row sets column widths; later all-dash rows get filled to that width
          -- per table: first |-row is the header (sets widths), second is the real separator,
          -- any later all-dash row is stretched to the header's column widths
          [[/^\|/ {
  if (!intable) {
    intable=1; r=0
    for (k in w) delete w[k]
    for (i=2; i<NF; i++) w[i]=length($i)
  }
  r++
  if (r>2 && /^\|( *-+ *\|)+ *$/) {
    out="|"
    for (i=2; i<NF; i++) { s=sprintf("%*s", w[i]-2, ""); gsub(/ /, "-", s); out=out " " s " |" }
    print out; next
  }
  print; next
}
{ intable=0; print }]],
        },
        stdin = true,
      },
    },

    formatters_by_ft = {
      lua = { "stylua" },

      javascript = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
      typescript = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
      javascriptreact = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
      typescriptreact = { "oxfmt", "prettierd", "prettier", stop_after_first = true },
      vue = { "prettierd", "prettier" },
      svelte = { "prettierd", "prettier" },
      json = { "prettierd", "jq" },
      jsonc = { "prettierd" },
      yaml = { "prettierd" },
      html = { "prettierd" },
      css = { "prettierd" },
      scss = { "prettierd" },
      -- prettier aligns the cells, then mdtablefill stretches dash-only rows to column width
      markdown = { "prettierd", "mdtablefill" },
      graphql = { "prettierd" },
      typst = { "typstyle" },

      sh = { "shfmt" },
      python = { "ruff_format", "black" },
      go = { "goimports", "gofmt" },
      rust = { "rustfmt" },
    },
  },
}
