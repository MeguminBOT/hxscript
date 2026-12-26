/** One way of running a script on one target. */
typedef Column = {
	/** Its name in the table, in `known-failing.txt` and as a file. */
	var name:String;

	/** What it runs on, for a person. */
	var target:String;

	/** The Haxe target it is built for, as `target.name` spells it. */
	var haxe:String;

	/** How a script runs there. */
	var how:String;

	/** Whether scripts are compiled, which decides what it is asked. */
	var compiled:Bool;

	/** Whether it is collected by the workflow on GitHub instead of by `conformance.sh` on its own. */
	var ?hosted:Bool;
}

/** Every column, in the order they are shown. */
class Columns {
	public static final ALL:Array<Column> = [
		{
			name: 'eval-interp',
			target: 'Haxe eval',
			haxe: 'eval',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'hxcpp-interp',
			target: 'hxcpp',
			haxe: 'cpp',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'hxcpp-cppia',
			target: 'hxcpp',
			haxe: 'cpp',
			how: 'cppia bytecode, JIT off',
			compiled: true
		},
		{
			name: 'hxcpp-cppia-jit',
			target: 'hxcpp',
			haxe: 'cpp',
			how: 'cppia bytecode, JIT on',
			compiled: true
		},
		{
			name: 'hl-interp',
			target: 'HashLink/C',
			haxe: 'hl',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'hl-bytecode',
			target: 'HashLink/C',
			haxe: 'hl',
			how: 'HashLink bytecode, jitted',
			compiled: true
		},
		{
			name: 'hlvm-interp',
			target: 'HashLink VM',
			haxe: 'hl',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'js-interp',
			target: 'JavaScript (node)',
			haxe: 'js',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'neko-interp',
			target: 'Neko',
			haxe: 'neko',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'python-interp',
			target: 'Python',
			haxe: 'python',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'java-interp',
			target: 'JVM',
			haxe: 'java',
			how: 'interpreter',
			compiled: false,
			hosted: true
		},
		{
			name: 'lua-interp',
			target: 'Lua',
			haxe: 'lua',
			how: 'interpreter',
			compiled: false,
			hosted: true
		},
		{
			name: 'php-interp',
			target: 'PHP',
			haxe: 'php',
			how: 'interpreter',
			compiled: false,
			hosted: true
		}
	];
}
