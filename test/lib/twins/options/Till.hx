package twins.options;

import haxe.ds.Option;
import haxe.ds.Either;

/** Enums of the library in everything that can hold one, and functions that take and give them. */
class Till {
	public static var yes:Bool = true;
	public static var opt:Option<Cents> = Some(1.5);
	public static var opts:Array<Option<Cents>> = [Some(1.5), None, Some(Cents.make(2.5))];
	public static var byName:Map<String, Option<Cents>> = ["a" => Some(1.5), "b" => None];
	public static var ei:Either<Cents, String> = Left(1.5);
	public static var ie:Either<String, Cents> = Right(1.5);
	public static var told = Some(Cents.make(1.5));
	public var own:Option<Cents> = Some(1.5);
	public var own2:Either<Cents, Array<Cents>> = Right([1.5, 2.5]);
	public function new(?o:Option<Cents>) { if (o != null) own = o; }
	public static function get(o:Option<Cents>):String return switch (o) { case Some(v): v.show(); case None: "none"; }
	public static function getl(o:Option<Array<Cents>>):String return switch (o) { case Some(v): v[0].show(); case None: "none"; }
	public static function gete(e:Either<Cents, String>):String return switch (e) { case Left(v): v.show(); case Right(s): s; }
	public static function or<T>(o:Option<T>, d:T):T return switch (o) { case Some(v): v; case None: d; }
	public static function some<T>(v:T):Option<T> return Some(v);
	public static function left<T>(v:T):Either<T, String> return Left(v);
	public static function map<T, S>(o:Option<T>, f:T->S):Option<S> return switch (o) { case Some(v): Some(f(v)); case None: None; }
	public static function give(b:Bool):Option<Cents> return b ? Some(1.5) : None;
	public static function giveb(b:Bool):Option<Cents> { if (b) return Some(1.5); return None; }
	public static function gives(n:Int):Either<Cents, String> return switch (n) { case 0: Left(1.5); case 1: Left(Cents.make(2.5)); case _: Right("no"); }
	public static function given(b:Bool) return b ? Some(Cents.make(1.5)) : None;
	public static function list():Array<Option<Cents>> return [for (i in 0...3) i == 1 ? None : Some(i + 0.5)];
	@:aside public static function reset():Void { opt = Some(1.5); opts = [Some(1.5), None, Some(Cents.make(2.5))]; byName = ["a" => Some(1.5), "b" => None]; ei = Left(1.5); ie = Right(1.5); told = Some(Cents.make(1.5)); }
}
enum Wrap { Held(o:Option<Cents>); Two(a:Either<Cents, String>, n:Int); Bare; }
typedef Maybe = Option<Cents>;
typedef Pair = {o:Option<Cents>, e:Either<Cents, String>};
abstract Cents(Int) {
	public inline function new(v:Int) this = v;
	@:from public static function make(v:Float):Cents return new Cents(Math.round(v * 100));
	@:op(A + B) static function add(a:Cents, b:Cents):Cents return new Cents(a.raw() + b.raw());
	public function show():String return "c" + this;
	public function raw():Int return this;
}
