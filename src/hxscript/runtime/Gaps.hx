package hxscript.runtime;

import hxscript.types.AbstractTools;

/** What a script finds where a list has nothing: outside of it, or where nothing was put. */
enum abstract Gap(Int) from Int to Int {
	/** Nobody asked for it yet. */
	var GUnasked = -1;

	/** Null: a script asks for that there, or the elements are no numbers and no truth values. */
	var GNull = 0;

	/** 0, as the elements are whole numbers. */
	var GWhole = 1;

	/** 0, as the elements are numbers with a fraction. */
	var GNumber = 2;

	/** False, as the elements are truth values. */
	var GTruth = 3;

	/** 0, as the elements are whole numbers of 64 bits. */
	var GLong = 4;

	/** What the elements themselves show, as only a type parameter is written for them. */
	var GShown = 5;

	/** Nothing is written about the elements, so that they show it themselves where nothing else tells. */
	var GUntold = 6;
}

/**
 * Tells what lists have where nothing was put.
 *
 * Where Haxe knows numbers and truth values as what they are, a list of them has 0 or false there. The lists of a script hold
 * anything, and have null there by themselves.
 */
@:cppFileCode('
static bool isPackedList(::cpp::VirtualArray_obj *list, bool isWhole, bool isNumber)
{
	::hx::ArrayStore store = list->store==::hx::arrayFixed && list->base ? list->base->getStoreType() : list->store;
	return store==::hx::arrayInt || (store==::hx::arrayBool && !isNumber) || (store==::hx::arrayFloat && !isWhole);
}
')
class Gaps {
	/** How many elements are looked at to tell what a list holds. */
	static inline var LOOKED:Int = 32;

	/** What is found, by the gap. */
	static final BLANKS:Array<Dynamic> = [null, 0, 0.0, false, Numbers.toLong(null)];

	/** @return The gap at which that is found. */
	public static function of(blank:Dynamic):Gap {
		return switch (Numbers.kind(blank)) {
			case Numbers.INT: GWhole;
			case Numbers.FLOAT: GNumber;
			case _: blank is Bool ? GTruth : Numbers.isLong(blank) ? GLong : GNull;
		}
	}

	/**
	 * @param gap What is written about a list.
	 * @param list The list.
	 * @param count How many of its elements count.
	 * @param more What is put into it as well, or null.
	 * @return What it has where nothing was put.
	 */
	public static function blank(gap:Gap, list:Array<Dynamic>, count:Int, more:Dynamic):Dynamic {
		return switch (gap) {
			case GShown | GUntold: shownBy(list, count, more);
			case _: BLANKS[gap];
		}
	}

	/** @return What is outside of a list, or null for an index that is not. */
	public static function outside(list:Array<Dynamic>, at:Int, gap:Gap):Dynamic {
		return at >= 0 && at < list.length ? null : blank(gap, list, list.length, null);
	}

	/** Fills a list up to an index with what it has where nothing was put. */
	public static function fill(list:Array<Dynamic>, to:Int, gap:Gap, more:Dynamic):Void {
		var count:Int = list.length;
		var v:Dynamic = to <= count ? null : blank(gap, list, count, more);
		if (v != null)
			for (i in count...to)
				#if hl Elements.put(list, i, v) #else list[i] = v #end;
	}

	/**
	 * Makes what is in a list what a type parameter stands for that it was made with.
	 *
	 * @param list The list.
	 * @param blank What that has for null: 0 where truth values become numbers.
	 * @param isWhole Whether numbers with a part become whole ones there.
	 */
	public static function close(list:Array<Dynamic>, blank:Dynamic, isWhole:Bool):Void {
		#if hl
		Elements.close(list, blank, isWhole);
		#else
		var isNumber:Bool = Numbers.kind(blank) != Numbers.NONE;
		#if cpp
		if (isPacked(list, isWhole, isNumber))
			return;
		#end
		for (i in 0...list.length) {
			var v:Dynamic = list[i];
			if (v == null)
				list[i] = blank;
			else if (isWhole && (v is Bool || Numbers.kind(v) == Numbers.FLOAT))
				list[i] = Numbers.toInt(v);
			else if (isNumber && v is Bool)
				list[i] = Numbers.toFloat(v);
		}
		#end
	}

	#if cpp
	/** @return Whether a list has nothing that is changed in it, as it stores truth values or numbers as what they are. */
	static inline function isPacked(list:Array<Dynamic>, isWhole:Bool, isNumber:Bool):Bool {
		return untyped __cpp__('isPackedList({0}.mPtr, {1}, {2})', list, isWhole, isNumber);
	}
	#end

	/** Makes a list longer with what it has where nothing was put, or with null. */
	public static function lengthen(list:Array<Dynamic>, to:Int, gap:Gap):Void {
		fill(list, to, gap, null);
		#if cpp
		while (list.length < to)
			list.push(null);
		#end
	}

	/** @return 0 when the elements are nothing but numbers, false when they are nothing but truth values, else null. */
	static function shownBy(list:Array<Dynamic>, count:Int, more:Dynamic):Dynamic {
		var shown:Gap = more == null ? GUntold : like(more);
		for (i in 0...(count < LOOKED ? count : LOOKED)) {
			if (shown == GNull)
				return null;
			var one:Gap = like(list[i]);
			shown = shown == GUntold || shown == one ? one
				: one == GNull || one == GTruth || shown == GTruth ? GNull : one == GLong || shown == GLong ? GLong : GNumber;
		}
		return shown == GUntold ? null : BLANKS[shown];
	}

	/** @return What lists of values like this one have where nothing was put. */
	static inline function like(v:Dynamic):Gap {
		return v == null ? GNull : of(AbstractTools.underlying(v));
	}
}
