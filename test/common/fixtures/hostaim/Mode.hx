package hostaim;

enum Mode {
	Idle;
	Locked;
	Near(distance:Int);
}
