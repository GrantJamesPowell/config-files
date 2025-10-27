set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath

call plug#begin('~/.vim/plugged')
" LSP
Plug 'neoclide/coc.nvim', {'branch': 'release'}
" Style
Plug 'morhetz/gruvbox'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
" Fuzzy search
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
" Tim Pope is Vim Pope
Plug 'tpope/vim-fugitive'
Plug 'tpope/vim-rhubarb'
Plug 'tpope/vim-abolish'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-vinegar'
Plug 'tpope/vim-projectionist'
Plug 'tpope/vim-endwise'
Plug 'tpope/vim-dispatch'
Plug 'tpope/vim-unimpaired'
" Tmux
Plug 'preservim/vimux'
Plug 'christoomey/vim-tmux-navigator'
" Some other niche things I like
Plug 'tommcdo/vim-exchange'
Plug 'godlygeek/tabular'
Plug 'vim-test/vim-test'
Plug 'GrantJamesPowell/QFGrep'
Plug 'skywind3000/asyncrun.vim'
" 'Lixir
Plug 'elixir-editors/vim-elixir'
" 'gpg
Plug 'jamessan/vim-gnupg'
call plug#end()

" Gruvbox
set number
autocmd vimenter * ++nested colorscheme gruvbox

" vim testlet test
let test#strategy = { 'nearest': 'neovim_sticky', 'file': 'neovim_sticky', 'suite': 'neovim_sticky'}
let g:test#neovim_sticky#kill_previous = 1  " Try to abort previous run
let g:test#preserve_screen = 0  " Clear screen from previous run
let test#neovim_sticky#reopen_window = 1 " Reopen terminal split if not visible
let test#python#runner = 'pytest'

function! SetNxProject()
  let filename = expand('%')
  let nx_project = matchstr(filename, '\(apps\|libs\)\/\zs.*\ze\/src\/.*.ts')
  if nx_project != ""
    let g:test#javascript#nx#project = nx_project 
  endif
endfunction

function! Tsc()
  let cmd = 'yarn nx tsc | grep "^.*: error"'

  let tsc_efm = &efm
  let tsc_efm ..= ',%f: line %l\, col %c\, %trror - ''%*[^'']'' %m'
  let tsc_efm ..= ',%f: line %l\, col %c\, %tarning - ''%*[^'']'' %m'
  let tsc_efm ..= ',%-G%.%#'

  let qfl = getqflist({'lines': systemlist(cmd), 'efm': tsc_efm})
  call setqflist(get(qfl, 'items', []))
  copen
endfunction

function! SetCurrentFileEnvVar()
  let $VIM_CURRENT_FILE = expand('%')
  let $NO_COLOR = 'true'
endfunction

augroup always_set_current_file_env_var
    autocmd!
    autocmd BufEnter *.ts :call SetCurrentFileEnvVar()
    autocmd BufEnter *.mts :call SetCurrentFileEnvVar()
    autocmd BufEnter *.tsx :call SetCurrentFileEnvVar()
augroup END

augroup vim_test
    autocmd!
    autocmd BufEnter *.ts :call SetNxProject()
    autocmd BufEnter *.mts :call SetNxProject()
    autocmd BufEnter *.tsx :call SetNxProject()
augroup END

" Dispatch
let g:dispatch_no_tmux_make = 1

" Rust
autocmd Filetype rust compiler cargo

" RipGrep
if executable("rg")
    set grepprg=rg\ --vimgrep\ --no-heading
    set grepformat=%f:%l:%c:%m,%f:%l:%m
endif


" Vimrc Stuff
syntax on

set nohlsearch

set splitright
set splitbelow

set tabstop=2
set shiftwidth=2
set expandtab
set wildmenu           " visual autocomplete for command menu
set lazyredraw         " redraw only wnen we need to (e.g., do not redraw when macros run)
set showmatch          " highlight matching parenthesis-like characters when you cursor over one
set incsearch          " search as characters are entered
set clipboard=unnamed  " use system clipboard
set backspace=indent,eol,start " allow backspacing over first insert
set autoread "reload after any file change
set iskeyword+=-

" do the smartcase search thing
set smartcase
set ignorecase

" autocomplete
set completeopt=menuone,longest

" Joining lines leaves cursor where it started
nnoremap J mzJ`z

"tab management (remember to turn off ctrl left/right to switch workspaces in
"mac settings)
nnoremap <C-Left> :tabprevious<CR>
nnoremap <C-Right> :tabnext<CR>

" terminal stuff

" Make escape go into normal mode
tnoremap <Esc> <C-\><C-n>
" Mirror tab navigation in terminal mode
tnoremap <C-Left> <C-\><C-n>:tabprevious<CR>
tnoremap <C-Right> <C-\><C-n>:tabnext<CR>

set grepprg=rg\ --vimgrep

set nocompatible              " be iMproved, required
filetype off                  " required

let mapleader = ","
" Git
map <Leader>g :tab Git <CR>
map <Leader>gc :tab Git commit<CR>
map <Leader>gdc :vert Git! diff --cached<CR>
" Search
map <Leader>f :Files <CR>
map <Leader>h :History <CR>
map <Leader>a :Ag <CR>
map <Leader>l :Lines <CR>
" File Manipulation
map <Leader>E :e. <CR>
map <Leader>e :Explore <CR>
" Trim Lines of trailing white space
map <Leader>c :%s/\s\+$//e<CR>
" Convenience
map <Leader>n :set number! <CR>
map <Leader>y :let @*=expand("%:p")<CR>
map <Leader>z :let @*=(expand("%:p") . ":" . line("."))<CR>
map <Leader>mf :Format<CR>
map <Leader>tf :TestFile<CR>
map <Leader>tl :TestLast<CR>
map <Leader>tn :TestNearest<CR>
map <Leader>tc :call Tsc()<CR>
nnoremap <Leader>ev :vsplit $MYVIMRC<cr>
nnoremap <Leader>sv :source $MYVIMRC<cr>
" Arrow keys broke for some god damn reason

" Fuck Caps Lock and :W
:command WQ wq
:command Wq wq
:command W w
:command Q q

" FZF
let g:fzf_buffers_jump = 1
let g:fzf_layout = { 'down': '40%' }
let $FZF_DEFAULT_COMMAND = 'ag -g ""'
autocmd! FileType fzf
autocmd  FileType fzf set laststatus=0 noshowmode noruler
  \| autocmd BufLeave <buffer> set laststatus=2 showmode ruler

" An action can be a reference to a function that processes selected lines
function! s:build_quickfix_list(lines)
  call setqflist(map(copy(a:lines), '{ "filename": v:val }'))
  copen
  cc
endfunction

let g:fzf_action = {
  \ 'ctrl-q': function('s:build_quickfix_list'),
  \ 'ctrl-t': 'tab split',
  \ 'ctrl-x': 'split',
  \ 'ctrl-v': 'vsplit' }

" setup where swp files are saved
set backupdir=~/.tmp
set directory=~/.tmp

" Coc Stuff

"Use 24-bit (true-color) mode in Vim/Neovim when outside tmux.
"If you're using tmux version 2.2 or later, you can remove the outermost $TMUX check and use tmux's 24-bit color support
"(see < http://sunaku.github.io/tmux-24bit-color.html#usage > for more information.)
if (empty($TMUX))
  if (has("nvim"))
    "For Neovim 0.1.3 and 0.1.4 < https://github.com/neovim/neovim/pull/2198 >
    let $NVIM_TUI_ENABLE_TRUE_COLOR=1
  endif
  "For Neovim > 0.1.5 and Vim > patch 7.4.1799 < https://github.com/vim/vim/commit/61be73bb0f965a895bfb064ea3e55476ac175162 >
  "Based on Vim patch 7.4.1770 (`guicolors` option) < https://github.com/vim/vim/commit/8a633e3427b47286869aa4b96f2bfc1fe65b25cd >
  " < https://github.com/neovim/neovim/wiki/Following-HEAD#20160511 >
  if (has("termguicolors"))
    set termguicolors
  endif
endif

" Set internal encoding of vim, not needed on neovim, since coc.nvim using some
" unicode characters in the file autoload/float.vim
set encoding=utf-8

" TextEdit might fail if hidden is not set.
set hidden

" Some servers have issues with backup files, see #649.
set nobackup
set nowritebackup

" Give more space for displaying messages.
set cmdheight=2

" Having longer updatetime (default is 4000 ms = 4 s) leads to noticeable
" delays and poor user experience.
set updatetime=300

" Don't pass messages to |ins-completion-menu|.
set shortmess+=c

" Always show the signcolumn, otherwise it would shift the text each time
" diagnostics appear/become resolved.
if has("nvim-0.5.0") || has("patch-8.1.1564")
  " Recently vim can merge signcolumn and number column into one
  set signcolumn=number
else
  " set signcolumn=yes
endif

" Use tab for trigger completion with characters ahead and navigate.
" NOTE: Use command ':verbose imap <tab>' to make sure tab is not mapped by
" other plugin before putting this into your config.
inoremap <silent><expr> <TAB>
      \ pumvisible() ? "\<C-n>" :
      \ coc#pum#visible() ? coc#pum#confirm() :
      \ <SID>check_back_space() ? "\<TAB>" :
      \ coc#refresh()
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<C-h>"

function! s:check_back_space() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Use <c-space> to trigger completion.
if has('nvim')
  inoremap <silent><expr> <c-space> coc#refresh()
else
  inoremap <silent><expr> <c-@> coc#refresh()
endif

" Use `[g` and `]g` to navigate diagnostics
" Use `:CocDiagnostics` to get all diagnostics of current buffer in location list.
nmap <silent> [a <Plug>(coc-diagnostic-prev)
nmap <silent> ]a <Plug>(coc-diagnostic-next)

" GoTo code navigation.
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

nmap <silent> <Leader>u <Plug>(coc-diagnostic-info)

" Use K to show documentation in preview window.
nnoremap <silent> <C-K> :CocCommand rust-analyzer.openDocs<CR>
nnoremap <silent> K :call <SID>show_documentation()<CR>

function! s:show_documentation()
  if (index(['vim','help'], &filetype) >= 0)
    execute 'h '.expand('<cword>')
  elseif (coc#rpc#ready())
    call CocActionAsync('doHover')
  else
    execute '!' . &keywordprg . " " . expand('<cword>')
  endif
endfunction

" Highlight the symbol and its references when holding the cursor.
autocmd CursorHold * silent call CocActionAsync('highlight')

" Move Terminals spawned to their own tab
autocmd User CocTerminalOpen wincmd T

" Symbol renaming.
nmap <leader>rn <Plug>(coc-rename)

augroup mygroup
  autocmd!
  " Setup formatexpr specified filetype(s).
  autocmd FileType typescript,json setl formatexpr=CocAction('formatSelected')
  " Update signature help on jump placeholder.
  autocmd User CocJumpPlaceholder call CocActionAsync('showSignatureHelp')
augroup end

" Applying codeAction to the selected region.
" Example: `<leader>aap` for current paragraph
xmap <leader>k  <Plug>(coc-codeaction-selected)
nmap <leader>k  <Plug>(coc-codeaction-selected)

" Remap keys for applying codeAction to the current buffer.
"nmap <leader>ac  <Plug>(coc-codeaction)
" Apply AutoFix to problem on the current line.
nmap <leader>j  <Plug>(coc-fix-current)

" Map function and class text objects
" NOTE: Requires 'textDocument.documentSymbol' support from the language server.
xmap if <Plug>(coc-funcobj-i)
omap if <Plug>(coc-funcobj-i)
xmap af <Plug>(coc-funcobj-a)
omap af <Plug>(coc-funcobj-a)
xmap ic <Plug>(coc-classobj-i)
omap ic <Plug>(coc-classobj-i)
xmap ac <Plug>(coc-classobj-a)
omap ac <Plug>(coc-classobj-a)

" Remap <C-f> and <C-b> for scroll float windows/popups.
if has('nvim-0.4.0') || has('patch-8.2.0750')
  nnoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"
  nnoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"
  inoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(1)\<cr>" : "\<Right>"
  inoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(0)\<cr>" : "\<Left>"
  vnoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"
  vnoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"
endif

" Use CTRL-S for selections ranges.
" Requires 'textDocument/selectionRange' support of language server.
" nmap <silent> <C-s> <Plug>(coc-range-select)
" xmap <silent> <C-s> <Plug>(coc-range-select)

" Add `:Format` command to format current buffer.
command! -nargs=0 Format :call CocAction('format')

" Add `:Fold` command to fold current buffer.
command! -nargs=? Fold :call     CocAction('fold', <f-args>)

" Add `:OR` command for organize imports of the current buffer.
command! -nargs=0 OR   :call     CocAction('runCommand', 'editor.action.organizeImport')

" Add (Neo)Vim's native statusline support.
" NOTE: Please see `:h coc-status` for integrations with external plugins that
" provide custom statusline: lightline.vim, vim-airline.
set statusline^=%{coc#status()}%{get(b:,'coc_current_function','')}

" Mappings for CoCList
" Show all diagnostics.
nnoremap <silent><nowait> <space>a  :<C-u>CocList --normal diagnostics<cr>
" Manage extensions.
"nnoremap <silent><nowait> <space>e  :<C-u>CocList extensions<cr>
" Fix Current
nmap <silent><nowait> <space>e <Plug>(coc-fix-current)
" Show commands.
nnoremap <silent><nowait> <space>c  :<C-u>CocList commands<cr>
" Find symbol of current document.
nnoremap <silent><nowait> <space>o  :<C-u>CocList outline<cr>
" Search workspace symbols.
nnoremap <silent><nowait> <space>s  :<C-u>CocList -I symbols<cr>
" Do default action for next item.
nnoremap <silent><nowait> <space>j  :<C-u>CocNext<CR>
" Do default action for previous item.
nnoremap <silent><nowait> <space>k  :<C-u>CocPrev<CR>
" Resume latest coc list.
nnoremap <silent><nowait> <space>p  :<C-u>CocListResume<CR>

" TS to JS type remappings
set includeexpr=substitute(v:fname,'.js','.ts','g')
