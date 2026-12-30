package twins.walks;

/** A list of links, whose field has the name of a method of what walks it. */
class Links<T> {
	var first:Null<Link<T>>;
	var last:Null<Link<T>>;

	public var length(default, null):Int = 0;

	public function new() {}

	public function add(item:T):Links<T> {
		var link = new Link(item, null);
		if (first == null)
			first = link;
		else
			last.next = link;
		last = link;
		length++;
		return this;
	}

	public function drop():Null<T> {
		if (first == null)
			return null;
		var item = first.item;
		first = first.next;
		length--;
		return item;
	}

	public function iterator():LinksIterator<T> return new LinksIterator(first);

	public function keyValueIterator():LinksPairs<T> return new LinksPairs(first);
}

private class Link<T> {
	public var item:T;
	public var next:Link<T>;

	public function new(item:T, next:Link<T>) {
		this.item = item;
		this.next = next;
	}
}

private class LinksIterator<T> {
	var at:Link<T>;

	public function new(at:Link<T>) this.at = at;

	public function hasNext():Bool return at != null;

	public function next():T {
		var item = at.item;
		at = at.next;
		return item;
	}
}

private class LinksPairs<T> {
	var index:Int = 0;
	var at:Link<T>;

	public inline function new(at:Link<T>) this.at = at;

	public inline function hasNext():Bool return at != null;

	public inline function next():{key:Int, value:T} {
		var item = at.item;
		at = at.next;
		return {value: item, key: index++};
	}
}

/** Counts down, by functions that can be given another value. */
class Down {
	var n:Int;

	public function new(n:Int) this.n = n;

	public dynamic function hasNext():Bool return n > 0;

	public dynamic function next():Int return n--;
}
