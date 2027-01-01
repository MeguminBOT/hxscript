/** One way of running a script on one target. */
typedef Column = {
	/** Its name in the table, in `known-failing.txt` and as a file. */
	var name:String;

	/** What it runs on, for a person. */
	var target:String;

	/** The Haxe target it is built for, as `target.name` spells it. */
	var haxe:String;

	/** Which of two ways of building for that target it is, for a question only one of them can be asked. */
	var ?form:String;

	/** How a script runs there. */
	var how:String;

	/** Whether scripts are compiled, which decides what it is asked. */
	var compiled:Bool;

	/** Whether the program has to say that machine code was made of what is compiled. */
	var ?jitted:Bool;

	/** Whether it is collected only when `conformance.sh` is given its name. */
	var ?named:Bool;
}

/** Every column, in the order they are shown. */
class Columns {
	public static final ALL:Array<Column> = [
		{
			name: 'eval-interp',
			target: 'Haxe eval',
			haxe: 'eval',
			how: 'interpreter',
			compiled: false,
			named: true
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
			compiled: true,
			jitted: true
		},
		{
			name: 'hl-interp',
			target: 'HashLink/C',
			haxe: 'hl',
			form: 'hlc',
			how: 'interpreter',
			compiled: false
		},
		{
			name: 'hl-bytecode',
			target: 'HashLink/C',
			haxe: 'hl',
			form: 'hlc',
			how: 'HashLink bytecode, jitted',
			compiled: true
		},
		{
			name: 'hlvm-interp',
			target: 'HashLink VM',
			haxe: 'hl',
			form: 'hlvm',
			how: 'interpreter',
			compiled: false,
			named: true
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
			compiled: false,
			named: true
		},
		{
			name: 'java-interp',
			target: 'JVM',
			haxe: 'java',
			how: 'interpreter',
			compiled: false,
			named: true
		},
		{
			name: 'lua-interp',
			target: 'Lua',
			haxe: 'lua',
			how: 'interpreter',
			compiled: false,
			named: true
		},
		{
			name: 'php-interp',
			target: 'PHP',
			haxe: 'php',
			how: 'interpreter',
			compiled: false,
			named: true
		}
	];
}
