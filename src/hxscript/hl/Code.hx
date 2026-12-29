package hxscript.hl;

#if hxscript_hl
import hxscript.hl.Bytecode.Instruction;

/** Where a local variable of a script is kept. */
typedef Home = {
	/** The register with its value, or with the object that holds it. */
	var reg:Int;

	/** The place of its value, as `Layout` writes it. */
	var place:String;

	/** The type of the object that holds it, which a closure and the code around it share, or -1 without one. */
	var cell:Int;
}

/** A loop while what it repeats is written. */
typedef Loop = {
	/** The jumps out of it. */
	var breaks:Array<Int>;

	/** The jumps to where it goes on with the next round. */
	var nexts:Array<Int>;

	/** How many handlers were waiting for an error when it began. */
	var traps:Int;
}

/** One function while it is written: its registers, its instructions and what is known at the place reached. */
class Code {
	/** The type of each register. */
	public var regs(default, null):Array<Int> = [];

	/** The instructions so far. */
	public var ops(default, null):Array<Instruction> = [];

	/** The local variables in reach. */
	public var homes:Map<String, Home> = [];

	/** The place of what the function gives. */
	public var gives:String;

	/** The register with `this` as its own class, or -1. */
	public var self:Int = -1;

	/** The loops around the place reached, the innermost last. */
	public var loops:Array<Loop> = [];

	/** How many handlers wait for an error at the place reached. */
	public var traps:Int = 0;

	/** The registers of each type that hold nothing now. */
	var free:Map<Int, Array<Int>> = [];

	/** The registers taken for what the statement being written works out, in that order. */
	var held:Array<Int> = [];

	/** @param gives The place of what the function gives. */
	public function new(gives:String) {
		this.gives = gives;
	}

	/** @return A register of a type that is never handed out again, which is what an argument needs. */
	public function add(type:Int):Int {
		return regs.push(type) - 1;
	}

	/** @return A register of a type that nothing else uses until it is given back. */
	public function take(type:Int):Int {
		var left:Null<Array<Int>> = free.get(type);
		return left == null || left.length == 0 ? add(type) : left.pop();
	}

	/** Gives a register back. */
	public function give(reg:Int):Void {
		var type:Int = regs[reg];
		var left:Null<Array<Int>> = free.get(type);
		if (left == null)
			free.set(type, [reg]);
		else
			left.push(reg);
	}

	/** @return A register of a type for a value that is needed until `release` is called with what `mark` said before. */
	public function temp(type:Int):Int {
		var reg:Int = take(type);
		held.push(reg);
		return reg;
	}

	/** @return What `release` has to know to give back every register that is taken from now on. */
	public inline function mark():Int {
		return held.length;
	}

	/** Gives back every register that was taken since `mark` was called. */
	public function release(mark:Int):Void {
		while (held.length > mark)
			give(held.pop());
	}

	/** Writes an instruction. */
	public inline function op(op:Opcode, args:Array<Int>):Void {
		ops.push({op: op, args: args});
	}

	/**
	 * Writes a jump to a place that is not reached yet.
	 *
	 * @param op The instruction.
	 * @param args What it takes in front of the distance.
	 * @return Which one it is, for `land`.
	 */
	public function jump(op:Opcode, args:Array<Int>):Int {
		args.push(0);
		return ops.push({op: op, args: args}) - 1;
	}

	/** Lets jumps end where the next instruction is written. */
	public function land(jumps:Array<Int>):Void {
		for (at in jumps) {
			var args:Array<Int> = ops[at].args;
			args[args.length - 1] = ops.length - at - 1;
		}
	}

	/** @return A place that `back` can jump to. */
	public function label():Int {
		op(OLabel, []);
		return ops.length - 1;
	}

	/** Jumps to a place that was passed already. */
	public function back(to:Int):Void {
		op(OJAlways, [to - ops.length - 1]);
	}
}
#end
