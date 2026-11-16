-- Headless integration spec for the editor indentation conventions.
--
-- Run via `scripts/test.sh`, or directly:
--   nvim --headless -c 'luafile tests/indentation_spec.lua'
--
-- Exit code 0 = all checks passed, 1 = at least one failed.

local dir = vim.fn.tempname()
vim.fn.mkdir(dir .. '/ec', 'p')

local function write(relpath, lines)
  local path = dir .. '/' .. relpath
  vim.fn.writefile(lines, path)
  return path
end

-- Fixtures
local new_ts = dir .. '/New.ts' -- deliberately not created
local new_java = dir .. '/New.java'
local new_rkt = dir .. '/New.rkt'
local new_yaml = dir .. '/New.yaml'
local new_txt = dir .. '/New.txt'
local new_py = dir .. '/New.py'
local tabbed_ts = write('tabbed.ts', { 'function f() {', '\tif (x) {', '\t\treturn 1', '\t}', '}' })
local fourspace_ts = write('fourspace.ts', { 'function f() {', '    if (x) {', '        return 1', '    }', '}' })
local twospace_ts = write('twospace.ts', { 'function f() {', '  if (x) {', '    return 1', '  }', '}' })
write('ec/.editorconfig', { 'root = true', '', '[*]', 'indent_style = space', 'indent_size = 2' })
local ec_ts = write('ec/foo.ts', { 'function f() {', '\tif (x) {', '\t\treturn 1', '\t}', '}' })

-- Expected resolved styles
local TABS_2 = { expandtab = false, shiftwidth = 2, tabstop = 2, softtabstop = 2 }
local TABS_4 = { expandtab = false, shiftwidth = 4, tabstop = 4, softtabstop = 4 }
local SPACES_2 = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = 2 }
local SPACES_4 = { expandtab = true, shiftwidth = 4, tabstop = 4, softtabstop = 4 }
-- editorconfig leaves softtabstop unset, which Neovim resolves to -1 ("use shiftwidth")
local EDITORCONFIG_SPACES_2 = { expandtab = true, shiftwidth = 2, tabstop = 2, softtabstop = -1 }

local failures = 0
local checks = 0

local function actual(buf)
  return {
    expandtab = vim.bo[buf].expandtab,
    shiftwidth = vim.bo[buf].shiftwidth,
    tabstop = vim.bo[buf].tabstop,
    softtabstop = vim.bo[buf].softtabstop,
  }
end

local function check(name, path, expected)
  checks = checks + 1
  -- Start from a clean buffer so no local option can leak between cases.
  vim.cmd('silent! enew!')
  vim.cmd('silent! edit! ' .. vim.fn.fnameescape(path))
  local got = actual(vim.api.nvim_get_current_buf())
  local ok = true
  for key, value in pairs(expected) do
    if got[key] ~= value then ok = false end
  end
  if ok then
    print('ok   - ' .. name)
  else
    failures = failures + 1
    print('FAIL - ' .. name)
    print('       expected ' .. vim.inspect(expected))
    print('       actual   ' .. vim.inspect(got))
  end
end

check('new .ts -> tabs, depth 2', new_ts, TABS_2)
check('new .java -> spaces, depth 4', new_java, SPACES_4)
check('new .rkt -> tabs, depth 2', new_rkt, TABS_2)
check('new .yaml -> spaces, depth 2', new_yaml, SPACES_2)
check('new .txt -> tabs, depth 4', new_txt, TABS_4)
check('existing tab .ts -> tabs, depth 2', tabbed_ts, TABS_2)
check('existing 4-space .ts -> spaces, depth 4', fourspace_ts, SPACES_4)
check('existing 2-space .ts -> spaces, depth 2', twospace_ts, SPACES_2)
check('editorconfig .ts -> spaces, depth 2', ec_ts, EDITORCONFIG_SPACES_2)
check('new .py -> spaces, depth 4 (ftplugin)', new_py, SPACES_4)

-- Whitespace display: no per-tab glyph once tabs are the default indent.
checks = checks + 1
if vim.o.listchars:find('»', 1, true) then
  failures = failures + 1
  print('FAIL - listchars hides the tab glyph (got ' .. vim.o.listchars .. ')')
else
  print('ok   - listchars hides the tab glyph')
end

print(('\n%d checks, %d failures'):format(checks, failures))
vim.fn.delete(dir, 'rf')
if failures > 0 then
  vim.cmd('cquit 1')
else
  vim.cmd('quit')
end
