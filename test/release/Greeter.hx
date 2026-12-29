/** Extended by the script of `Host`, which only works when the package's build setup has run. */
class Greeter {
	public function new() {}

	public function greet():String {
		return 'from the ' + whom();
	}

	function whom():String {
		return 'host';
	}
}
