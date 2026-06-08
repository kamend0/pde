""" PLUGINS
" Note: To update plugins, run :PlugInstall in vim.

call plug#begin('~/.local/share/nvim/plugged')

" List your plugins here
Plug 'rhysd/vim-clang-format'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-sensible'
Plug 'tpope/vim-surround'
Plug 'catppuccin/nvim', { 'as': 'catppuccin' }
Plug 'neovim/nvim-lspconfig'
Plug 'saghen/blink.cmp', { 'branch': 'v1' }
Plug 'rafamadriz/friendly-snippets'
Plug 'rrethy/vim-illuminate'
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

call plug#end()


""" PLUGINS CONFIG

" vim-clang-format
let g:clang_format#auto_format = 1 			" Registers the BufWritePre hook
let g:clang_format#code_style = "file" 		" Defer to .clang-format file at root
nnoremap <F6> :ClangFormat<CR>				" Format on demand (safe: bails on error)

" vim-commentary
filetype plugin indent on                             " something
autocmd FileType c,cpp setlocal commentstring=//\ %s  " use // commenting


""" KEY REMAPPINGS

" Tab to indent; shift-tab to unindent
nnoremap <Tab> >>
nnoremap <S-Tab> <<
inoremap <S-Tab> <C-d>

" Quit *without saving* with F2
nnoremap <F2> :q<CR>
inoremap <F2> <ESC>:q<CR>

" Save with F4
nnoremap <F4> :w<CR>
inoremap <F4> <ESC>:w<CR>a

" Save and quit with F8
nnoremap <F8> :wq<CR>
inoremap <F8> <ESC>:wq<CR>

" Remove all trailing whitespace by pressing F5
nnoremap <F5> :let _s=@/<Bar>:%s/\s\+$//e<Bar>:let @/=_s<Bar><CR>

" Comment toggling: on the back of vim-commentary plugin
nmap Q gcc
vmap Q gc
" imap Q <ESC>gcca

" En and em dashes: map two and three dashes to each respectively.
" En dashes are for ranges (dates, numbers, etc). 
" Em dashes are for breaks and pauses.
inoremap -- –
inoremap --- —


""" SAFETY NET

" Persistent undo: undo history survives closing the file, so even a bad
" formatter run is recoverable with `u` after reopening.
set undofile
set undodir=~/.vim/undo//


""" VISUALS

" Color scheme
colorscheme catppuccin

" Editor stuff

set number            						" Show current line number
set relativenumber      					" Show relative line number

set cc=81             						" Ruler at 80
highlight ColorColumn ctermbg=darkgreen 	" Ruler color
set ruler

set tabstop=4
set shiftwidth=4
set expandtab
set autoindent
set cindent

" Syntax highlighting
set t_Co=256
syntax off

set showmatch 								" Highlight matching braces
set comments=sl:/*,mb:\ *,elx:\ */			" Intelligent comments


""" FILE-SPECIFIC FORMATTERS

"" Markdown (.md)

" Automatically wrap lines >= 80 characters long when typing
autocmd FileType markdown setlocal textwidth=80 formatoptions+=t

" Run prettier on save. Capture output and only write it back if prettier
" exited cleanly, so a parse error never replaces the buffer with its message.
function! PrettierFormat(parser)
    let l:view = winsaveview()
    let l:out = systemlist('prettier --prose-wrap always --parser ' . a:parser, getline(1, '$'))
    if v:shell_error == 0
        silent keepmarks keepjumps %delete _
        call setline(1, l:out)
    else
        echohl ErrorMsg | echom 'prettier failed (buffer left untouched)' | echohl None
    endif
    call winrestview(l:view)
endfunction

autocmd BufWritePre *.md call PrettierFormat('markdown')
autocmd BufWritePre *.html call PrettierFormat('html')
autocmd BufWritePre *.css call PrettierFormat('css')
autocmd BufWritePre *.svelte call PrettierFormat('svelte')

""" Lua Stuff
"" NOTE: Really should either translate all of the above to Lua or the below
"" 	 to vimscript. Probably the former.
lua << EOF
-- LSPs
vim.lsp.enable('ts_ls') -- TypeScript
vim.lsp.enable('emmet_language_server') -- Svelte, but for blink messages
vim.lsp.enable('svelte') -- Svelte, duh


-- blink show error messages under cursor
vim.o.updatetime = 250  -- ms til window pops up 
vim.api.nvim_create_autocmd("CursorHold", {
  buffer = bufnr,
  callback = function()
    local opts = {
      focusable = false,
      close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
      border = 'rounded',
      source = 'always',
      prefix = ' ',
      scope = 'cursor',
    }
    vim.diagnostic.open_float(nil, opts)
  end,
})

-- enable treesitter
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'svelte' },
  callback = function() vim.treesitter.start() end,
})

EOF

