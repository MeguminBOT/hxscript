package locked;

/** What a test keeps scripts away from: by its name, by its module's or by its package's. */
class Vault {
	public static var gold:Int = 5;

	public var held:Int = 7;

	public function new() {}

	public static function open():String return 'open';

	/** For a script that is `using` it. */
	public static function weigh(n:Int):Int return n * 100;

	public function count():Int return held;
}

/** Another class of the same module. */
class VaultKey {
	public static function cut():String return 'cut';
}

/** An enum of the same module. */
enum VaultDoor {
	Shut;
	Ajar(by:Int);
}
