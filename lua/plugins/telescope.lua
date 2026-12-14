return {
  'nvim-telescope/telescope.nvim', tag = 'v0.2.0',
      dependencies = { 'nvim-lua/plenary.nvim' },
      keys={
	      {'<leader>pf', "<cmd>Telescope find_files<cr>", desc = 'Telescope find files' },
          {mode='v', '<leader>pf', "\"zy<cmd>exec 'Telescope find_files default_text=' . escape(@z, ' ')<cr>",  desc = 'Find Files (Visual)' },
	      {'<leader>ps', "<cmd>Telescope live_grep<cr>", desc = 'Telescope live grep' },
          {mode='v', '<leader>ps', "\"zy<cmd>exec 'Telescope grep_string default_text=' . escape(@z, ' ')<cr>", desc = 'Find by Grep (Visual)' },
      }
    }
