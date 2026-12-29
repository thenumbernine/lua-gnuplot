-- Run from the repository root with lua tests/plot_expressions.lua.
-- Exercise generated commands without launching gnuplot.
local gnuplot = require 'gnuplot'
local function check(args, expected)
	local filename = os.tmpname()
	local originalExec = gnuplot.exec
	gnuplot.exec = function() return true, 'exit', 0 end
	args.output = 'unused.png'
	args.savecmds = filename
	local ok, err = pcall(gnuplot, args)
	gnuplot.exec = originalExec
	if not ok then
		os.remove(filename)
		error(err)
	end
	local file = assert(io.open(filename))
	local commands = file:read('*a')
	file:close()
	os.remove(filename)
	assert(commands == expected, commands)
end

local prefix = "set terminal png size 800,600\nset output 'unused.png'\n"
local suffix = "set output"
local cases = {
	{{}, ''},
	{{{'x'}}, 'plot x\n'},
	{{{splot=true, 'x+y'}}, 'splot x+y\n'},
	{{{'x', 'x**2', 'x**3'}}, 'plot x, x**2, x**3\n'},
	{{{splot=true, 'x+y', 'x-y', 'x*y'}}, 'splot x+y, x-y, x*y\n'},
	{{{'x','x**2'}, {splot=true, 'x+y', 'x-y'}}, 'plot x, x**2\nsplot x+y, x-y\n'},
	{{{datafile='points.dat', using='1:2', 'x', 'x**2'}}, "plot 'points.dat' using 1:2, x, x**2\n"},
	{{{splot=true, datafile='points.dat', using='1:2:3', 'x+y', 'x-y'}}, "splot 'points.dat' using 1:2:3, x+y, x-y\n"},
}
local failed = 0
for i, case in ipairs(cases) do
	local ok, err = pcall(check, case[1], prefix..case[2]..suffix)
	if not ok then
		failed = failed + 1
		io.stderr:write('case '..i..': '..tostring(err)..'\n')
	end
end
assert(failed == 0, failed..' of '..#cases..' plot expression checks failed')
print(#cases..' plot expression checks passed')
