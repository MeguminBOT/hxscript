package hxscript.macro;

#if macro
import haxe.macro.Compiler;
import haxe.macro.Context;
import haxe.macro.Type;
#end

/**
 * Keeps the standard-library types scripts reach by reflection from being eliminated.
 */
class Keep {
	/**
	 * The types always kept. `-D hxscript_keep=StringTools,haxe.Json` adds others without editing this list.
	 */
	public static var types:Array<String> = [
		'IntIterator',
		'Reflect',
		'Type',
		'haxe.ds.StringMap',
		'EReg',
		'List',
		'haxe.ds.List',
		'Lambda',
		'Date',
		'Sys'
	];

	/**
	 * The rest of the standard library, kept so that a script finds the same types and members whatever the program
	 * around it happens to use. What talks to the system, `sys` and the platforms' own packages, is not among them.
	 *
	 * `-D hxscript_short_library` leaves these out, which makes the program smaller and has scripts reach only what it
	 * uses itself.
	 */
	public static var library:Array<String> = [
		'DateTools',
		'Math',
		'Std',
		'StringBuf',
		'StringTools',
		'Xml',
		'haxe.Constraints',
		'haxe.EnumTools',
		'haxe.Exception',
		'haxe.Int64Helper',
		'haxe.Json',
		'haxe.Log',
		'haxe.Resource',
		'haxe.Serializer',
		'haxe.Template',
		'haxe.Timer',
		'haxe.Unserializer',
		'haxe.Utf8',
		'haxe.ValueException',
		'haxe.crypto.Adler32',
		'haxe.crypto.Base64',
		'haxe.crypto.BaseCode',
		'haxe.crypto.Crc32',
		'haxe.crypto.Hmac',
		'haxe.crypto.Md5',
		'haxe.crypto.Sha1',
		'haxe.crypto.Sha224',
		'haxe.crypto.Sha256',
		'haxe.ds.ArraySort',
		'haxe.ds.BalancedTree',
		'haxe.ds.Either',
		'haxe.ds.EnumValueMap',
		'haxe.ds.GenericStack',
		'haxe.ds.IntMap',
		'haxe.ds.ListSort',
		'haxe.ds.ObjectMap',
		'haxe.ds.Option',
		'haxe.ds.WeakMap',
		'haxe.exceptions.ArgumentException',
		'haxe.exceptions.NotImplementedException',
		'haxe.exceptions.PosException',
		'haxe.format.JsonParser',
		'haxe.format.JsonPrinter',
		'haxe.http.HttpBase',
		'haxe.io.BufferInput',
		'haxe.io.Bytes',
		'haxe.io.BytesBuffer',
		'haxe.io.BytesInput',
		'haxe.io.BytesOutput',
		'haxe.io.Encoding',
		'haxe.io.Eof',
		'haxe.io.Error',
		'haxe.io.FPHelper',
		'haxe.io.Input',
		'haxe.io.Output',
		'haxe.io.Path',
		'haxe.io.StringInput',
		'haxe.iterators.ArrayIterator',
		'haxe.iterators.ArrayKeyValueIterator',
		'haxe.iterators.DynamicAccessIterator',
		'haxe.iterators.DynamicAccessKeyValueIterator',
		'haxe.iterators.HashMapKeyValueIterator',
		'haxe.iterators.MapKeyValueIterator',
		'haxe.iterators.RestIterator',
		'haxe.iterators.RestKeyValueIterator',
		'haxe.iterators.StringIterator',
		'haxe.iterators.StringIteratorUnicode',
		'haxe.iterators.StringKeyValueIterator',
		'haxe.iterators.StringKeyValueIteratorUnicode',
		'haxe.rtti.CType',
		'haxe.rtti.Meta',
		'haxe.rtti.Rtti',
		'haxe.rtti.XmlParser',
		'haxe.xml.Parser',
		'haxe.xml.Printer',
		'haxe.zip.Compress',
		'haxe.zip.Entry',
		'haxe.zip.FlushMode',
		'haxe.zip.Huffman',
		'haxe.zip.InflateImpl',
		'haxe.zip.Reader',
		'haxe.zip.Tools',
		'haxe.zip.Uncompress',
		'haxe.zip.Writer'
	];

	/**
	 * Pulls every type in `types` and `library` into the build and marks it, along with its fields, as kept.
	 */
	public static function run():Void {
		#if macro
		if (Context.defined('hxscript_no_keep'))
			return;

		if (!Context.defined('hxscript_short_library'))
			types = types.concat(library);

		var asked:Null<String> = Context.definedValue('hxscript_keep');

		if (asked != null) {
			for (raw in asked.split(',')) {
				var one:String = StringTools.trim(raw);
				if (one.length > 0 && types.indexOf(one) < 0)
					types.push(one);
			}
		}

		for (path in types) {
			// Not recursive: these are exact type paths, and a recursive filter on a name like `Type`
			Compiler.addGlobalMetadata(path, '@:keep', false, true, true);
		}

		Natives.reveal('Sys');

		// Typing a path is what puts it in the build. Deferred, because a type asked for too early is
		Context.onAfterInitMacros(function():Void {
			for (path in types) {
				try {
					for (type in Context.getModule(path))
						mark(type);
				} catch (e:Dynamic) {}
			}
		});
		#end
	}

	#if macro
	/**
	 * Marks a type of a module that is to be kept: one beside the type the module is named after, or a class the compiler
	 * had loaded before `run` could ask for the metadata, as it does with `haxe.Exception`.
	 */
	static function mark(type:Type):Void {
		var cls:Null<ClassType> = switch (type) {
			case TInst(ref, _): ref.get();
			case TEnum(ref, _):
				if (!ref.get().meta.has(':keep'))
					ref.get().meta.add(':keep', [], ref.get().pos);
				null;
			default: null;
		};

		if (cls == null || cls.isExtern || cls.meta.has(':keep'))
			return;

		cls.meta.add(':keep', [], cls.pos);
		var fields:Array<ClassField> = cls.statics.get().concat(cls.fields.get());
		if (cls.constructor != null)
			fields.push(cls.constructor.get());

		for (field in fields) {
			if (!field.meta.has(':keep'))
				field.meta.add(':keep', [], field.pos);
		}
	}
	#end
}
