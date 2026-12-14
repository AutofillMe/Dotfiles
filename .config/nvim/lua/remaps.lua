local function map(mode, lhs, rhs, opts)
  local options = { silent = true }
  if opts then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.keymap.set(mode, lhs, rhs, options)
end

map({"n", "v"}, ";", ":")

map("n", "<Esc>", function()
    vim.cmd "nohlsearch"
    vim.fn.setreg("/", "")
end, { desc = "Clear all highlights" })

-- General Navigation
map("n", "<C-h>", "<C-w>h", { desc = "Switch window left" })
map("n", "<C-l>", "<C-w>l", { desc = "Switch window right" })
map("n", "<C-j>", "<C-w>j", { desc = "Switch window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Switch window up" })

-- Terminal stuff
map("n", "<leader>h", function()
    vim.cmd "split"
    vim.cmd "terminal"
    vim.cmd("resize " .. math.floor(vim.o.lines / 3))
    vim.cmd "startinsert"
end, { desc = "Term Open terminal in [H]orizontal split" })

map("n", "<leader>v", function()
    vim.cmd "vsplit"
    vim.cmd "terminal"
    vim.cmd "startinsert"
end, { desc = "Term Open terminal in [V]ertical split" })

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Term Exit terminal mode" })
map("n", "<A-k>", ":resize +2<CR>", { desc = "Increase window height" })
map("n", "<A-j>", ":resize -2<CR>", { desc = "Decrease window height" })
map("n", "<A-l>", ":vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<A-h>", ":vertical resize +2<CR>", { desc = "Increase window width" })

-- File Navigation
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Smart move line(s) down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Smart move line(s) up" })
map("v", "<Tab>", ">gv", { desc = "Indent selection" })
map("v", "<S-Tab>", "<gv", { desc = "Unindent selection" })
map("n", "n", "nzzzv", { desc = "Search stay centered next" })
map("n", "N", "Nzzzv", { desc = "Search stay centered previous" })
map("n", "Y", "y$", { desc = "Yank to end of line" })

-- Paste without replace
map("x", "p", [["_dP]], { desc = "Paste without replace" })

-- Disable select mode
map({ "n", "v" }, "gh", "<nop>")
map({ "n", "v" }, "gH", "<nop>")

-- Macro stuff
map("n", "Q", "@@")

-- Blackhole
map("n", "x", '"_x', { desc = "Cut letter to void" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete selection to void" })

-- Cool tools from @ThePrimeagen
map(
    "n",
    "<leader>rr",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
    { desc = "CMD Find and Replace" }
)
map("n", "<leader>rx", "<cmd>!chmod +x %<CR>", { desc = "CMD chmod +x <file>" })

-- goto definition split from @ProgrammingHeadache
map("n", "gs", function()
    vim.cmd "vsplit"
    vim.cmd "wincmd l"
    vim.lsp.buf.definition()
end, { desc = "LSP [G]oto Def and [S]plit" })

-- Treesitter context aware incremental selection
map("x", "v", "an", { remap = true, desc = "Expand treesitter selection" })
map("x", "<BS>", "in", { remap = true, desc = "Shrink treesitter selection" })

-- diff current buffer against saved
map("n", "<leader>rd", vim.cmd.DiffBuf, { desc = "[D]iff current buffer" })
