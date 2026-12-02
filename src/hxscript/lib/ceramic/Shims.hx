package hxscript.lib.ceramic;

#if ceramic
import ceramic.AlphaColor;
import ceramic.App;
import ceramic.AssetId;
import ceramic.AssetOptions;
import ceramic.Assets;
import ceramic.Color;
import ceramic.Entity;
import ceramic.Fragment;
import ceramic.Input;
import ceramic.NineSlice;
import ceramic.Repeat;
import ceramic.Screen;
import ceramic.Shader;
import ceramic.ShaderAsset;
import ceramic.Texture;
import ceramic.Transform;
import ceramic.Visual;
import haxe.io.Bytes;

/**
 * ceramic members that have no runtime form, re-registered as real closures (ceramic 2.3.0).
 *
 * ceramic writes its overloaded members as `extern inline overload`, which leaves them no runtime
 * form, so `input.keyPressed(KeyCode.SPACE)` or `visual.scale(2)` in a script found nothing to call.
 * Each shim works out from its arguments which overload the call meant and calls that overload, so
 * what runs is ceramic's own body, the `plugin_elements` focus check included, and nothing here
 * restates it.
 *
 * Only members a script is likely to reach are here. Left out: `Equal.arrayEqual`,
 * `Triangulate.triangulate`, `TextureAtlasPacker.add`, `Scroller.computeTargetPageIndex` and
 * `Assets.ensureShader`, whose work `Assets.ensure` does with an id written out.
 *
 * Written against 2.3.0, which is what `#if (ceramic >= "2.3.0")` says: ceramic's define carries its
 * commit after the version, `2.3.0-d79dfc5`, and compares as the version alone.
 */
class Shims {
	/**
	 * Registers one shim through the setup registrar.
	 *
	 * @param key `<fully.qualified.Owner>.<method>`.
	 * @param shim Receives the receiver and the call arguments.
	 */
	static function set(key:String, shim:(o:Dynamic, args:Array<Dynamic>) -> Dynamic):Void {
		hxscript.setup.Shims.set(key, shim);
	}

	/** Registers every ceramic member whose runtime form the library does not carry. */
	public static function register():Void {
		#if (ceramic >= "2.3.0")
		input();
		screen();
		visual();
		assets();
		app();
		parts();
		shader();
		#end
	}

	#if (ceramic >= "2.3.0")
	/**
	 * Key, scan code and gamepad polling. Each takes an optional last `owner`, which only matters with
	 * `plugin_elements`, where it lets an entity read input while a UI window has focus.
	 */
	static function input():Void {
		set('ceramic.Input.keyPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.keyPressed(args[0], args[1]) : input.keyPressed(args[0]);
		});
		set('ceramic.Input.keyJustPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.keyJustPressed(args[0], args[1]) : input.keyJustPressed(args[0]);
		});
		set('ceramic.Input.keyJustReleased', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.keyJustReleased(args[0], args[1]) : input.keyJustReleased(args[0]);
		});
		set('ceramic.Input.scanPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.scanPressed(args[0], args[1]) : input.scanPressed(args[0]);
		});
		set('ceramic.Input.scanJustPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.scanJustPressed(args[0], args[1]) : input.scanJustPressed(args[0]);
		});
		set('ceramic.Input.scanJustReleased', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			return args.length > 1 ? input.scanJustReleased(args[0], args[1]) : input.scanJustReleased(args[0]);
		});
		set('ceramic.Input.gamepadPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			if (args.length > 2)
				return input.gamepadPressed(args[0], args[1], args[2]);
			return input.gamepadPressed(args[0], args[1]);
		});
		set('ceramic.Input.gamepadJustPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			if (args.length > 2)
				return input.gamepadJustPressed(args[0], args[1], args[2]);
			return input.gamepadJustPressed(args[0], args[1]);
		});
		set('ceramic.Input.gamepadJustReleased', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var input:Input = o;
			if (args.length > 2)
				return input.gamepadJustReleased(args[0], args[1], args[2]);
			return input.gamepadJustReleased(args[0], args[1]);
		});
	}

	/** Mouse and touch polling, with the same optional `owner` as the keys, and screenshots. */
	static function screen():Void {
		set('ceramic.Screen.mousePressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.mousePressed(args[0], args[1]) : screen.mousePressed(args[0]);
		});
		set('ceramic.Screen.mouseJustPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.mouseJustPressed(args[0], args[1]) : screen.mouseJustPressed(args[0]);
		});
		set('ceramic.Screen.mouseJustReleased', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.mouseJustReleased(args[0], args[1]) : screen.mouseJustReleased(args[0]);
		});
		set('ceramic.Screen.touchPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.touchPressed(args[0], args[1]) : screen.touchPressed(args[0]);
		});
		set('ceramic.Screen.touchJustPressed', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.touchJustPressed(args[0], args[1]) : screen.touchJustPressed(args[0]);
		});
		set('ceramic.Screen.touchJustReleased', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;
			return args.length > 1 ? screen.touchJustReleased(args[0], args[1]) : screen.touchJustReleased(args[0]);
		});

		set('ceramic.Screen.toPng', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var screen:Screen = o;

			if (args.length > 1) {
				var path:String = args[0];
				var done:() -> Void = args[1];
				screen.toPng(path, done);
			} else {
				var done:(data:Bytes) -> Void = args[0];
				screen.toPng(done);
			}

			return null;
		});
	}

	/** The two `Visual` members most scripts call, and the texture export. */
	static function visual():Void {
		set('ceramic.Visual.scale', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var visual:Visual = o;

			if (args.length > 1)
				visual.scale(args[0], args[1]);
			else
				visual.scale(args[0]);

			return null;
		});

		set('ceramic.Visual.hits', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var visual:Visual = o;
			return args.length > 2 ? visual.hits(args[0], args[1], args[2]) : visual.hits(args[0], args[1]);
		});

		/**
		 * The path, when there is one, is the only `String` the call can start with: the other overload
		 * starts with the optional `reversePremultiplyAlpha`, and either may end there without it.
		 */
		set('ceramic.Texture.toPng', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var texture:Texture = o;

			if (Std.isOfType(args[0], String)) {
				var path:String = args[0];
				var reverse:Bool = args.length > 2 ? args[1] : true;
				var done:() -> Void = args[args.length - 1];
				texture.toPng(path, reverse, done);
			} else {
				var reverse:Bool = args.length > 1 ? args[0] : true;
				var done:(data:Bytes) -> Void = args[args.length - 1];
				texture.toPng(reverse, done);
			}

			return null;
		});
	}

	/**
	 * Adding an asset to load, and reading a shader back. With `plugin_shade` either may be given a
	 * shader class rather than an id, and a class is the one argument here that is a `Class`.
	 */
	static function assets():Void {
		/**
		 * `variant` and `options` are both optional and of different types, so a call may skip the first
		 * and pass the second, as `assets.add(Images.HERO, {premultiplyAlpha: true})` does. What is not
		 * a `String` in second place is the options.
		 */
		set('ceramic.Assets.add', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var assets:Assets = o;

			#if plugin_shade
			if (Std.isOfType(args[0], Class)) {
				var shader:Class<shade.Shader> = args[0];
				var options:AssetOptions = args[1];
				assets.add(shader, options);
				return null;
			}
			#end

			var id:AssetId<Dynamic> = args[0];
			var named:Bool = args.length < 2 || args[1] == null || Std.isOfType(args[1], String);
			var variant:String = named ? args[1] : null;
			var options:AssetOptions = named ? args[2] : args[1];
			assets.add(id, variant, options);

			return null;
		});

		set('ceramic.Assets.shader', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var assets:Assets = o;

			if (Std.isOfType(args[0], Class)) {
				var shader:Class<Shader> = args[0];
				return assets.shader(shader);
			}

			var name:String = args[0];
			var variant:String = args[1];
			return assets.shader(name, variant);
		});

		set('ceramic.Assets.shaderAsset', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var assets:Assets = o;

			#if plugin_shade
			if (Std.isOfType(args[0], Class)) {
				var shader:Class<shade.Shader> = args[0];
				return assets.shaderAsset(shader);
			}
			#end

			var name:String = args[0];
			var variant:String = args[1];
			var asset:ShaderAsset = assets.shaderAsset(name, variant);
			return asset;
		});
	}

	/**
	 * The two deferred-callback members. A leading `owner` is what tells the overloads apart, since a
	 * callback the owner was destroyed before is skipped; `oncePostFlushImmediate` can be called with
	 * two arguments either way, so there the first being a function is what decides it.
	 */
	static function app():Void {
		set('ceramic.App.onceImmediate', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var app:App = o;

			if (args.length > 1) {
				var owner:Entity = args[0];
				var handle:() -> Void = args[1];
				app.onceImmediate(owner, handle);
			} else {
				var handle:() -> Void = args[0];
				app.onceImmediate(handle);
			}

			return null;
		});

		set('ceramic.App.oncePostFlushImmediate', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var app:App = o;

			if (Reflect.isFunction(args[0])) {
				var handle:() -> Void = args[0];
				var defer:Bool = args.length > 1 && args[1] != null ? args[1] : true;
				app.oncePostFlushImmediate(handle, defer);
			} else {
				var owner:Entity = args[0];
				var handle:() -> Void = args[1];
				var defer:Bool = args.length > 2 && args[2] != null ? args[2] : true;
				app.oncePostFlushImmediate(owner, handle, defer);
			}

			return null;
		});
	}

	/** Shorthands of the visuals that cut or tile a texture, and fragment lookup. */
	static function parts():Void {
		set('ceramic.NineSlice.slice', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var nine:NineSlice = o;

			if (args.length > 3)
				nine.slice(args[0], args[1], args[2], args[3]);
			else if (args.length > 1)
				nine.slice(args[0], args[1]);
			else
				nine.slice(args[0]);

			return null;
		});

		set('ceramic.NineSlice.rendering', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var nine:NineSlice = o;

			if (args.length > 1)
				nine.rendering(args[0], args[1]);
			else
				nine.rendering(args[0]);

			return null;
		});

		set('ceramic.Repeat.spacing', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var repeat:Repeat = o;

			if (args.length > 1)
				repeat.spacing(args[0], args[1]);
			else
				repeat.spacing(args[0]);

			return null;
		});

		set('ceramic.Repeat.repeat', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var repeat:Repeat = o;

			if (args.length > 1)
				repeat.repeat(args[0], args[1]);
			else
				repeat.repeat(args[0]);

			return null;
		});

		set('ceramic.Repeat.mirror', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var repeat:Repeat = o;

			if (args.length > 1)
				repeat.mirror(args[0], args[1]);
			else
				repeat.mirror(args[0]);

			return null;
		});

		set('ceramic.Fragment.get', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var fragment:Fragment = o;

			if (args.length > 1) {
				var type:Class<Entity> = args[1];
				return fragment.get(args[0], type);
			}

			return fragment.get(args[0]);
		});
	}

	/**
	 * Uniform setters. A colour argument is the one shape that cannot be told apart by count:
	 * `setVec4(name, color)` takes a `Color` or an `AlphaColor`, and both arrive as the `Int` they
	 * wrap. A `Color` has no alpha byte, so one is read as an `AlphaColor` when it has, and a fully
	 * transparent `AlphaColor` is set as the opaque colour of the same RGB.
	 */
	static function shader():Void {
		set('ceramic.Shader.setVec3', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var shader:Shader = o;

			if (args.length > 2)
				shader.setVec3(args[0], args[1], args[2], args[3]);
			else {
				var color:Color = args[1];
				shader.setVec3(args[0], color);
			}

			return null;
		});

		set('ceramic.Shader.setVec4', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var shader:Shader = o;

			if (args.length > 2)
				shader.setVec4(args[0], args[1], args[2], args[3], args[4]);
			else {
				var value:Int = args[1];

				if ((value >>> 24) == 0) {
					var color:Color = value;
					shader.setVec4(args[0], color);
				} else {
					var color:AlphaColor = value;
					shader.setVec4(args[0], color);
				}
			}

			return null;
		});

		set('ceramic.Shader.setMat3', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var shader:Shader = o;

			if (args.length > 2)
				shader.setMat3(args[0], args[1], args[2], args[3], args[4], args[5], args[6], args[7], args[8],
					args[9]);
			else {
				var transform:Transform = args[1];
				shader.setMat3(args[0], transform);
			}

			return null;
		});

		set('ceramic.Shader.setMat4', function(o:Dynamic, args:Array<Dynamic>):Dynamic {
			var shader:Shader = o;

			if (args.length > 2)
				shader.setMat4(args[0], args[1], args[2], args[3], args[4], args[5], args[6], args[7], args[8],
					args[9], args[10], args[11], args[12], args[13], args[14], args[15], args[16]);
			else {
				var transform:Transform = args[1];
				shader.setMat4(args[0], transform);
			}

			return null;
		});
	}
	#end
}
#end
