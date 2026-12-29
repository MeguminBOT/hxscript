package hxscript.hl;

#if (hl && hxscript_hl)
import hxscript.compile.Layout.Plan;
import hxscript.hl.TypeEntry.Field;
import hxscript.hl.TypeEntry.Proto;

/** A class of a batch the way HashLink lays it out. */
@:structInit
class Form {
	/** What it offers to the code that uses it. */
	public var plan:Plan;

	/** The class of the batch it extends, or null. */
	public var base:Null<Form>;

	/** The class of the host it extends, or null. */
	public var host:Null<hl.Type>;

	/** The type of its objects. */
	public var type:Int;

	/** The type of the class as a value, which has its static variables and functions as fields. */
	public var holder:Int;

	/** The global with the class as a value. */
	public var global:Int;

	/** How many variables its objects have, with those of its base classes. */
	public var fieldCount:Int;

	/** How many methods can be called by their seat, with those of its base classes. */
	public var seatCount:Int;

	/** Its own variables. */
	public var fields:Array<Field> = [];

	/** Where each of its own variables lies. */
	public var places:Map<String, Int> = [];

	/** Its own methods. */
	public var protos:Array<Proto> = [];

	/** The seat of each of its own methods, for those that have one. */
	public var seats:Map<String, Int> = [];

	/** The functions its own variables hold from the start: the variable, then the function. */
	public var bindings:Array<Int> = [];

	/** The function of each of its own methods. */
	public var methods:Map<String, Int> = [];

	/** The function of each of its static functions, its constructor among them. */
	public var functions:Map<String, Int> = [];

	/** What the class as a value has. */
	public var statics:Array<Field> = [];

	/** Where each of that lies. */
	public var staticPlaces:Map<String, Int> = [];

	/** @return The class of the batch nearest to this one that has a method, or null. */
	public function declaring(name:String):Null<Form> {
		var at:Null<Form> = this;
		while (at != null && !at.methods.exists(name))
			at = at.base;
		return at;
	}

	/** @return The class of the batch nearest to this one that has a constructor, or null. */
	public function constructing():Null<Form> {
		var at:Null<Form> = this;
		while (at != null && !at.functions.exists('new'))
			at = at.base;
		return at;
	}

	/** @return The seat of a method, or -1 when it can only be called by its name. */
	public function seatOf(name:String):Int {
		var at:Null<Form> = this;
		while (at != null) {
			var seat:Null<Int> = at.seats.get(name);
			if (seat != null)
				return seat;
			at = at.base;
		}
		return -1;
	}

	/** @return Where a variable lies, or -1 when none of its classes in the batch declares it. */
	public function placeOf(name:String):Int {
		var at:Null<Form> = this;
		while (at != null) {
			var place:Null<Int> = at.places.get(name);
			if (place != null)
				return place;
			at = at.base;
		}
		return -1;
	}
}
#end
