" ~/.vimrc — configuration for Zig, PHP, Flutter/Dart, C#/.NET, Rust,
" C/C++, JS/TS, Markdown, XML, shell, Python, Go…
set nocompatible

" --- Line wrapping ---
set wrap
set linebreak

" --- Line numbers ---
set number
set relativenumber

" --- Default indentation (4 spaces) ---
set autoindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

" --- Search ---
set incsearch
set hlsearch
set ignorecase
set smartcase

" --- Comfort ---
set showcmd
set scrolloff=5
set mouse=a
set encoding=utf-8
syntax on
filetype plugin indent on

" --- Netrw file explorer ---
let g:netrw_banner = 0            " no banner at the top
let g:netrw_liststyle = 3         " tree view
let g:netrw_browse_split = 4      " open files in the previous window
let g:netrw_altv = 1              " vertical splits open on the right
let g:netrw_winsize = 25          " explorer width (%) when split
let g:netrw_keepdir = 1           " stay in the current directory
let g:netrw_hide = 1              " hide files listed below by default
let g:netrw_list_hide = '\(^\|\s\s\)\zs\.\S\+'   " hide dotfiles
let g:netrw_list_hide .= ',\(^\|\s\s\)\zs\(build\|node_modules\|vendor\|target\)\S*'  " hide build artifacts (comma-separated)

" --- Netrw shortcuts ---
" <C-e>: toggle the file explorer (Lexplore opens and closes it)
nnoremap <silent> <C-e> :Lexplore<CR>

" <Leader>h (backslash-h): toggle file hiding and refresh the listing
function! s:ToggleNetrwHide()
  let g:netrw_hide = 1 - g:netrw_hide
  if &filetype ==# 'netrw'
    " <C-l> is netrw's native refresh mapping
    execute "normal \<C-l>"
  endif
  echo 'netrw hiding: ' . (g:netrw_hide ? 'on' : 'off')
endfunction
nnoremap <silent> <Leader>h :call <SID>ToggleNetrwHide()<CR>

" --- Per-language indentation ---
" 2 spaces : dart, js/ts, json/html/css, markdown, xml, sh, yaml
" 4 spaces : zig, php, cs, rust, c/c++, python
" tabs     : go (gofmt convention)
augroup languages
  autocmd!
  autocmd FileType dart            setlocal shiftwidth=2 tabstop=2 softtabstop=2 expandtab
  autocmd FileType zig             setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType php             setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType cs              setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType rust            setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType c,cpp,cuda,objc,objcpp setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType python          setlocal shiftwidth=4 tabstop=4 softtabstop=4 expandtab
  autocmd FileType go              setlocal shiftwidth=4 tabstop=4 softtabstop=4 noexpandtab
  autocmd FileType javascript,typescript,javascriptreact,typescriptreact,json,html,css,scss,yaml,vue setlocal shiftwidth=2 tabstop=2 softtabstop=2 expandtab
  autocmd FileType markdown,xml,sh setlocal shiftwidth=2 tabstop=2 softtabstop=2 expandtab
augroup END

" --- Auto-format on save ---
" Every branch is kept even when the tool is missing (silent no-op).
" Prettier (js/ts/md/…): project-local version first, global fallback.
function! s:FormatOnSave()
  let l:ft = &filetype
  let l:dir = expand('%:p:h')
  if l:ft == 'dart' && executable('dart')
    silent execute '!dart format % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'zig' && executable('zig')
    silent execute '!zig fmt % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'php' && executable('php-cs-fixer')
    " use the project config if found (searched up from the file's dir),
    " otherwise fall back to PSR-12 ; < /dev/null avoids the interactive
    " prompt when no config exists
    let l:cfg = findfile('.php-cs-fixer.php', l:dir . ';')
    if empty(l:cfg)
      let l:cfg = findfile('.php-cs-fixer.dist.php', l:dir . ';')
    endif
    if !empty(l:cfg)
      silent execute '!cd ' . shellescape(l:dir) . ' && php-cs-fixer fix ' . shellescape(expand('%:p')) . ' </dev/null >/dev/null 2>&1'
    else
      silent execute '!php-cs-fixer fix --rules=@PSR12 ' . shellescape(expand('%:p')) . ' </dev/null >/dev/null 2>&1'
    endif
    silent edit!
  elseif l:ft == 'rust' && executable('rustfmt')
    silent execute '!rustfmt --edition 2021 % >/dev/null 2>&1'
    silent edit!
  elseif (l:ft == 'c' || l:ft == 'cpp' || l:ft == 'cuda' || l:ft == 'objc' || l:ft == 'objcpp') && executable('clang-format')
    silent execute '!clang-format -i % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'xml' && executable('xmllint')
    silent execute '!xmllint --format % -o % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'sh' && executable('shfmt')
    silent execute '!shfmt -w % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'python' && executable('black')
    silent execute '!black -q % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'cs' && executable('csharpier')
    silent execute '!csharpier % >/dev/null 2>&1'
    silent edit!
  elseif l:ft == 'go' && executable('gofmt')
    silent execute '!gofmt -w % >/dev/null 2>&1'
    silent edit!
  elseif (l:ft == 'javascript' || l:ft == 'typescript' || l:ft == 'javascriptreact'
        \ || l:ft == 'typescriptreact' || l:ft == 'json' || l:ft == 'html'
        \ || l:ft == 'css' || l:ft == 'scss' || l:ft == 'markdown'
        \ || l:ft == 'vue' || l:ft == 'yaml')
    let l:local = l:dir . '/node_modules/.bin/prettier'
    if executable(l:local)
      silent execute '!' . shellescape(l:local) . ' --write % >/dev/null 2>&1'
      silent edit!
    elseif executable('prettier')
      silent execute '!prettier --write % >/dev/null 2>&1'
      silent edit!
    endif
  endif
endfunction
autocmd BufWritePost * call s:FormatOnSave()
