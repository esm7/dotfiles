" Install vim-plug if we don't already have it
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
    \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')

Plug 'tpope/vim-fugitive'
Plug 'junegunn/fzf.vim'
Plug 'tpope/vim-vinegar'
" Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'editorconfig/editorconfig-vim'
Plug 'oguzbilgic/vim-gdiff'
Plug 'dkarter/bullets.vim'
" Plug 'alvan/vim-closetag'
" Markdown preview with :MarkdownPreview
Plug 'iamcco/markdown-preview.nvim', { 'do': 'cd app && yarn install' }
" Don't auto-close
let g:mkdp_auto_close = 0

" Syntax
Plug 'mboughaba/i3config.vim'
Plug 'ekalinin/Dockerfile.vim'

" Dev
" Plug 'prabirshrestha/async.vim', { 'on': [] }
" Plug 'jiangmiao/auto-pairs', { 'on': [] }
" Plug 'Vimjas/vim-python-pep8-indent', { 'on': [] }
" Plug 'Shougo/echodoc.vim', { 'on': [] }
" Plug 'pangloss/vim-javascript', { 'on': [] }
" Plug 'leafgarland/typescript-vim', { 'on': [] }
" Plug 'cstrahan/vim-capnp', { 'on': [] }



let mapleader=" "

if has("nvim")
	Plug 'neovim/nvim-lspconfig'

	" Split navigation - one set of C-h/j/k/l across vim splits and whatever
	" multiplexer surrounds vim. Which one it is cannot change during the
	" process's life, so it is picked once, here:
	"   inside a herdr pane ($HERDR_PANE_ID) -> vim-herdr-navigation
	"   otherwise                            -> vim-kitty-navigator
	" https://github.com/knubie/vim-kitty-navigator
	" https://github.com/paulbkim-dev/vim-herdr-navigation
	Plug 'knubie/vim-kitty-navigator', {'do': 'cp ./*.py ~/.config/kitty/'}
	if !empty($HERDR_PANE_ID)
		" vim-herdr-navigation owns C-h/j/k/l inside a herdr pane. Its nvim
		" half maps unconditionally and degrades to a bare wincmd outside
		" herdr, so it must only ever be loaded under this guard.
		let g:kitty_navigator_no_mappings = 1
		let s:herdr_nav = split(glob('~/.config/herdr/plugins/github/vim-herdr-navigation-*/editor/nvim.lua'), "\n")
		if len(s:herdr_nav) && filereadable(s:herdr_nav[0])
			execute 'luafile' s:herdr_nav[0]
		endif
	endif
	" Terminal mode navigation with Ctrl+h/j/k/l (excluding fzf popups)
	autocmd TermOpen * if @% !~# 'fzf' && @% !~# 'FZF' |
		\ tnoremap <buffer> <C-h> <C-\><C-n><C-w>h |
		\ tnoremap <buffer> <C-j> <C-\><C-n><C-w>j |
		\ tnoremap <buffer> <C-k> <C-\><C-n><C-w>k |
		\ tnoremap <buffer> <C-l> <C-\><C-n><C-w>l |
		\ endif
	" netrw maps <C-h>/<C-l> buffer-locally (hide-edit/refresh), shadowing the
	" navigators' global mappings. Re-assert them with a dispatcher that picks
	" the surrounding multiplexer the same way. The logic is duplicated here
	" because both navigators keep their move functions script-local.
	function! s:SplitNavigate(wincmd, dir) abort
		let l:prev = winnr()
		execute 'wincmd ' . a:wincmd
		if winnr() != l:prev
			return
		endif
		if !empty($HERDR_PANE_ID)
			let l:herdr = empty($HERDR_BIN_PATH) ? 'herdr' : $HERDR_BIN_PATH
			call system(shellescape(l:herdr) . ' pane focus --direction '
				\ . shellescape(a:dir) . ' --pane ' . shellescape($HERDR_PANE_ID))
		else
			let l:neighbor = {'left': 'left', 'down': 'bottom', 'up': 'top', 'right': 'right'}
			call system('kitty @ focus-window --match neighbor:' . l:neighbor[a:dir])
		endif
	endfunction
	autocmd FileType netrw nnoremap <buffer> <silent> <C-h> :call <SID>SplitNavigate('h', 'left')<CR>
	autocmd FileType netrw nnoremap <buffer> <silent> <C-l> :call <SID>SplitNavigate('l', 'right')<CR>

	" Completions
	"Plug 'echasnovski/mini.completion'
	Plug 'saghen/blink.cmp', { 'tag': '*' }
	set pumheight=5
	inoremap <silent> <C-p> <C-o>:lua vim.lsp.buf.signature_help()<CR>

	" Highlight
	Plug 'echasnovski/mini.cursorword'
    autocmd FileType * call MiniCursorwordCheck()
    function! MiniCursorwordCheck() abort
        if index(['css', 'cpp', 'html', 'python', 'typescript', 'javascript', 'svelte', 'bash', 'vim'], &filetype) == -1
            let b:miniacursorword_disable = v:true
        endif
    endfunction

	Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}
	hi @lsp.type.variable guifg=NONE

	Plug 'windwp/nvim-autopairs'
	Plug 'windwp/nvim-ts-autotag'

	Plug 'nvim-lualine/lualine.nvim'
	Plug 'sindrets/diffview.nvim'
	Plug 'nvim-tree/nvim-web-devicons'
	set laststatus=3
	Plug 'maxmx03/solarized.nvim'

	Plug 'leafOfTree/vim-svelte-plugin'
	let g:svelte_indent_script = 0
	let g:svelte_indent_style = 0
	let g:svelte_preprocessors = ['typescript']
	let g:vim_svelte_plugin_load_full_syntax = 1
	let g:vim_svelte_plugin_use_typescript = 1

	Plug 'JoosepAlviste/nvim-ts-context-commentstring'

	" -- Avante -- see in https://github.com/yetone/avante.nvim --
	" Deps
	"Plug 'stevearc/dressing.nvim'
	"Plug 'nvim-lua/plenary.nvim'
	"Plug 'MunifTanjim/nui.nvim'
	Plug 'MeanderingProgrammer/render-markdown.nvim'
	" Optional deps
	" Plug 'HakonHarnes/img-clip.nvim', { 'on': [] }
	" Plug 'zbirenbaum/copilot.lua', { 'on': [] }
	"Plug 'yetone/avante.nvim', { 'branch': 'main', 'do': 'make' }

	" -- Claude Code plugin
	"Plug 'coder/claudecode.nvim'
	"Plug 'folke/snacks.nvim'
	
	" -- Copilot
	Plug 'zbirenbaum/copilot.lua'

	" --- CodeCompanion
	Plug 'olimorris/codecompanion.nvim'
	Plug 'nvim-lua/plenary.nvim'

	" Show line diagnostics
	nmap <Leader>d :lua vim.diagnostic.open_float(0, {scope="line"})<CR>
	" Map ]e and [e to jump to next/prev LSP error (similarly to ]d and [d
	" jumping to any diagnostic)
	nnoremap [e :lua vim.diagnostic.jump({count = -1, severity = vim.diagnostic.severity.ERROR, float = true})<CR>
	nnoremap ]e :lua vim.diagnostic.jump({count = 1, severity = vim.diagnostic.severity.ERROR, float = true})<CR>

else
	set laststatus=2
	Plug 'altercation/vim-colors-solarized'
endif

call plug#end()


syntax enable
source ~/.vimrc.base
set background=light
silent! colorscheme solarized
set nocompatible
set nobackup
set noswapfile
set number
set relativenumber
set numberwidth=4
set tabstop=4
set shiftwidth=4
set softtabstop=4
set mouse=a
set autoread
set nosol
" Trying to respond to Esc faster, see https://www.johnhawthorn.com/2012/09/vi-escape-delays/
set timeoutlen=150 ttimeoutlen=0
set wildmenu
set wildmode=longest,list
set wildignorecase
set spelllang=en_us
set listchars=tab:>-
set scrolloff=2
" Toggle paste mode
" Toggle line numbers (i.e. for easy copy over tmux).
" TODO: find a good way to toggle breaks (currently in the first time F3 is used, 
" showbreak is removed)
nnoremap <F3> :set nu! rnu!<CR>:set showbreak=<CR>
" Toggle display of special characters
nnoremap <F4> :set list!<CR>
" Turn off highlight
nnoremap <F9> :nohl<CR>
inoremap <F9> <C-o>:nohl<CR>
" Show by F10 the highlight name
map <F10> :echo "hi<" . synIDattr(synID(line("."),col("."),1),"name") . '> trans<'
			\ . synIDattr(synID(line("."),col("."),0),"name") . "> lo<"
			\ . synIDattr(synIDtrans(synID(line("."),col("."),1)),"name") . ">"<CR>

set autoindent
set smartindent
filetype plugin indent on
silent! set breakindent
silent! set showbreak=↳\ 
" Indent Python `func(\n` just one space rather than two
let g:pyindent_open_paren = '&sw'
" Indentation for C comments, see:
" https://www.reddit.com/r/vim/comments/9kz5rk/format_of_c_comments/
au FileType cpp setlocal comments=s1:/*,m:\ ,ex-4:*/,://
set cinoptions=c4N-sg0
au BufNewFile,BufRead *.ejs set filetype=ejs

let g:netrw_liststyle = 1
let g:netrw_timefmt = "%a %Y-%m-%d %T"
let g:netrw_bufsettings = 'noma nomod nu nowrap ro nobl'
let g:netrw_winsize = 25
let g:netrw_sort_by = 'name'

" Don't abandon buffers when they get hidden, allowing to switch between
" buffers with unsaved changes.
" Ideally we'd just 'set hidden', however this creates an issue with netrw.
" As a workaround, keep 'nohidden', and use an autocmd to set non-netrw
" buffers to hidden: https://github.com/tpope/vim-vinegar/issues/13
set nohidden
augroup netrw_buf_hidden_fix
    autocmd!

    " Set all non-netrw buffers to bufhidden=hide
    autocmd BufWinEnter *
                \  if &ft != 'netrw'
                \|     set bufhidden=hide
                \| endif

augroup end

function! OpenNetrwAndRevealCurrentFile()
  let l:current_file = expand('%:p')
  execute 'Explore %:p:h'
  if filereadable(l:current_file)
    call search('\V'.fnamemodify(l:current_file, ':t'), 'cw')
  endif
endfunction

nnoremap <silent> - :call OpenNetrwAndRevealCurrentFile()<CR>

" Switch buffers with Alt+Left/Right or Alt+h/l
nnoremap <M-Left> :bp<CR>
nnoremap <M-Right> :bn<CR>
nnoremap <M-h> :bp<CR>
nnoremap <M-l> :bn<CR>

set rtp+=~/.fzf

" Completion menu options. Source for some of them:
" http://vim.wikia.com/wiki/Make_Vim_completion_popup_menu_work_just_like_in_an_IDE
" Make completion menus accept the longest matching string
"set completeopt=longest,menuone
" Make Enter accept the selected entry in a completion menu
" inoremap <expr> <CR> pumvisible() ? "\<C-y>" : "\<C-g>u\<CR>"
" Make ^P select the first entry
" inoremap <expr> <C-p> '<C-p><C-r>=pumvisible() ? "\<lt>Down>" : ""<CR>'
" Move up and down in autocomplete with <c-j> and <c-k>
inoremap <expr> <c-j> ("\<C-n>")
inoremap <expr> <c-k> ("\<C-p>")
" imap <c-space> <Plug>(asyncomplete_force_refresh)
" inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
" inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
" inoremap <expr> <cr> pumvisible() ? "\<C-y>\<cr>" : "\<cr>"
" autocmd! CompleteDone * if pumvisible() == 0 | pclose | endif
" Make ^F in insert mode the same as ^X^F and also select the first entry
" inoremap <expr> <C-f> '<C-x><C-f><C-r>=pumvisible() ? "\<lt>Down>" : ""<CR>'

" Map Ctrl+h to the path of the current file when in command mode
cmap <C-h> %:p:h

" Remove the '=' sign from being counted as a file name, because it sometimes 
" interferes with the ability to properly find a file name with ^X^F
set isfname-==

set clipboard^=unnamedplus

set title
let &titlestring = 'nvim: ' . substitute(expand('%:p'), expand('$HOME'), '~', '')

" Set search highlight and its color
hi Search ctermfg='red' guifg='white' guibg='#e69370'
hi IncSearch ctermfg=DarkMagenta guibg='#cb4b16' guifg='white'
set hlsearch
" TIP: debug the following with ':so $VIMRUNTIME/syntax/hitest.vim'
" hi Type ctermfg=DarkBlue
hi Operator cterm=bold
hi MatchParen gui=underline,bold guibg=LightMagenta
hi SpellBad gui=underline guisp=red
hi Statement gui=bold
hi Parameter gui=NONE
autocmd FileType javascript,typescript,svelte hi Function guifg=NONE | hi Property guifg=NONE | hi Constant guifg=NONE
hi DiagnosticVirtualTextHint guifg=NONE
hi link DiagnosticVirtualTextHint Comment
" Use regular monospace fonts for comments rather than the non-monospace
" default in the theme
hi Comment gui=NONE
hi Pmenu NONE
hi link Pmenu StatusLine
hi Include guifg=NONE
" Split colors
hi Split guibg=red guifg=red
hi SplitActive guibg=red guifg=red
set winhl=VertSplit:Split,VertSplitActive:SplitActive,HorSplit:Split,HorSplitActive:SplitActive

if has('gui_running')
	set guioptions-=T " no toolbar
	set anti enc=utf-8
	set guifont=Office\ Code\ Pro\ 11
	set lines=40 columns=100
endif

au FileType markdown set wrap linebreak
au FileType markdown set conceallevel=3
au FileType markdown setlocal spell
au FileType markdown set nofoldenable
au FileType yaml setlocal ts=2 sts=2 sw=2 expandtab
au FileType typescript,svelte iabbrev imp import { } from '';<Left><Left>
au FileType svelte iabbrev prop let { name } = $props<{ name: Type }>();

" Note: there is code that turns off spell checking for Markdown in
" ~/.vim/after/syntax/markdown.vim
" (it must be loaded after the syntax file)

" Powerline modifiers
"let g:airline_theme='bubblegum'
"let g:airline#extensions#tabline#enabled = 1
"let g:airline_section_y = ""
"let g:airline#extensions#whitespace#checks = [ ]
"let g:airline#extensions#tabline#buffer_min_count = 2

" <Leader>g to vimgrep the word under the cursor

" <Leader>f to grep something recursively and case-insensitive, and position
" the cursor where you'd enter text
if executable('rg') && executable('fzf')
	" Make Ripgrep search only the text, not the file name, see https://github.com/junegunn/fzf.vim/issues/346
	command! -bang -nargs=* Rg call fzf#vim#grep("rg --column --line-number --no-heading --color=always --smart-case ".shellescape(<q-args>), 1, {'options': '--delimiter : --nth 4..'}, <bang>0)
	set grepprg=rg\ --vimgrep
	nnoremap <Leader>r :Rg<CR>
	nnoremap <Leader>s :silent grep -i 
	map <Leader>g :silent grep! <cword><CR>:copen<CR>
else
	nnoremap <Leader>s :grep -RIi  *<LEFT><LEFT>
	map <Leader>g :silent grep! <cword> *<CR>:copen<CR>
endif
if executable('fd')
	let $FZF_DEFAULT_COMMAND = 'fd --type f --color=never'
endif
let $FZF_DEFAULT_OPTS = '--bind=tab:toggle+up,btab:toggle+down'
" <Leader>f to run fzf search
map <Leader>f :Files<CR>
map <C-S-n> :Files<CR>
map <Leader>b :Buffers<CR>
map <Leader>q :bd<CR>
map <Leader>w :w<CR>:bd<CR>
" Split
nmap <Leader>= <C-w>s<C-w>w

nnoremap <F5> :source ~/dotfiles/vimrc.dev<CR>

