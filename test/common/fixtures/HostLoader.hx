/** A base for scripts to extend whose method throws for one input, on its own and when called back. */
class HostLoader {
	public var log:Array<String> = [];

	public function new() {}

	public function load(path:String):String {
		if (path == '')
			throw 'empty';

		log.push(path);
		return 'host:' + path;
	}

	public function ask(path:String):String {
		return load(path);
	}
}
