return {
  {
    "mrjones2014/smart-splits.nvim",
    -- Must not be lazy loaded: the tmux backend marks the pane as running nvim on load
    lazy = false,
    dependencies = {
      { "smart-splits-nvim/backend-tmux", main = "smart-splits-backend-tmux" },
      { "smart-splits-nvim/backend-zellij-lua", main = "smart-splits-backend-zellij-lua" },
    },
    opts = {
      mux = {
        -- The first backend that detects its multiplexer wins
        backend = { "smart-splits-backend-tmux", "smart-splits-backend-zellij-lua" },
      },
    },
    keys = {
      {
        "<C-h>",
        function()
          require("smart-splits").move_cursor_left()
        end,
        mode = { "n", "t", "v" },
      },
      {
        "<C-j>",
        function()
          require("smart-splits").move_cursor_down()
        end,
        mode = { "n", "t", "v" },
      },
      {
        "<C-k>",
        function()
          require("smart-splits").move_cursor_up()
        end,
        mode = { "n", "t", "v" },
      },
      {
        "<C-l>",
        function()
          require("smart-splits").move_cursor_right()
        end,
        mode = { "n", "t", "v" },
      },
    },
  },
}
