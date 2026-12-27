package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Type;
#end

/**
 * Build macro applied to an abstract of the host so that scripts can use it.
 *
 * Nothing about the abstract changes. A class is made beside it that holds its declaration, as `Library` writes it down.
 */
class Abstract {
	#if macro
	/** The packages of Haxe itself. */
	static final OWN:Array<String> = ['haxe', 'macro', 'cpp', 'cs', 'flash', 'hl', 'java', 'js', 'lua', 'neko', 'php', 'python'];
	#end

	/** Lends the abstract being built to scripts, unless it is one of Haxe's own or no other module can name it. */
	public static macro function build():Array<Field> {
		var found:Null<AbstractType> = switch (Context.getLocalType()) {
			case TInst(_.get() => {kind: KAbstractImpl(_.get() => type)}, _): type;
			case _: null;
		}

		if (found == null || found.isPrivate || OWN.contains(found.pack[0]) || found.meta.has(':coreType'))
			return null;

		var lender:Array<String> = Library.lender(AbstractWriter.pathOf(found)).split('.');
		var pos:Position = Context.currentPos();

		/** The declaration is written once this is typed, when every member of the abstract is known. */
		Context.defineType({
			pack: lender.slice(0, -1),
			name: lender[lender.length - 1],
			pos: pos,
			meta: [{name: ':keep', pos: pos}, {name: ':nullSafety', params: [macro Off], pos: pos}],
			kind: TDClass(),
			fields: [
				{
					name: 'entries',
					access: [APublic, AStatic],
					kind: FVar(macro :Array<hxscript.lib.stdlib.Abstracts.Declared>, macro hxscript.macro.Library.lend($v{found.module}, $v{found.name})),
					pos: pos
				}
			]
		});

		return null;
	}
}
