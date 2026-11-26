return {
   "lervag/vimtex",
   lazy = false,
   -- DO NOT lazy load, reverse search won't work
   -- Use init for configuration, don't use the more common "config", see
   -- https://github.com/lervag/vimtex?tab=readme-ov-file#installation
   init = function()
      vim.g.vimtex_view_method = "sioyek"
      -- Open the quickfix window only on compile errors, not on warnings
      vim.g.vimtex_quickfix_open_on_warning = 0
      -- The macOS app does not put sioyek on PATH
      local mac_sioyek = "/Applications/sioyek.app/Contents/MacOS/sioyek"
      if vim.fn.executable("sioyek") == 0 and vim.fn.executable(mac_sioyek) == 1 then
         vim.g.vimtex_view_sioyek_exe = mac_sioyek
      end
      -- Reverse search walks vimtex's list of nvim sockets and silently stops
      -- at the first dead one, so on exit drop this instance and dead sockets
      vim.api.nvim_create_autocmd("VimLeavePre", {
         callback = function()
            local ok, log = pcall(vim.fn["vimtex#cache#path"], "nvim_servernames.log")
            if not ok or vim.fn.filereadable(log) == 0 then
               return
            end
            local live = vim.tbl_filter(function(server)
               return server ~= vim.v.servername and vim.uv.fs_stat(server) ~= nil
            end, vim.fn.readfile(log))
            vim.fn.writefile(live, log)
         end,
      })
   end,
}
