package utils;

import haxe.Json;
import openfl.utils.Assets;

class TranslationService
{
	private static var _loadedLang:String = "";
	private static var _strings:Map<String, String> = new Map();

	public static function load(?locale:String):Void
	{
		var target = (locale != null && locale != "") ? locale : GameData.lang;
		if (target == _loadedLang && _strings != null)
			return;

		_strings = new Map();
		var path = 'assets/locales/${target}.json';
		if (!Assets.exists(path))
			path = "assets/locales/en-US.json";

		if (Assets.exists(path))
		{
			try
			{
				var raw = Assets.getText(path);
				var parsed:Dynamic = Json.parse(raw);
				flattenObject(parsed, "");
			}
			catch (e:Dynamic)
			{
				trace('[TranslationService] Failed to parse $path: $e');
			}
		}

		_loadedLang = target;
	}

	private static function flattenObject(obj:Dynamic, prefix:String):Void
	{
		if (obj == null)
			return;

		for (field in Reflect.fields(obj))
		{
			var val:Dynamic = Reflect.field(obj, field);
			if (val == null)
				continue;

			var key = (prefix == "") ? field : '$prefix.$field';
			if (Std.isOfType(val, String) || Std.isOfType(val, Float) || Std.isOfType(val, Int) || Std.isOfType(val, Bool))
				_strings.set(key, Std.string(val));
			else
				flattenObject(val, key);
		}
	}

	public static function get(key:String, ?args:Array<Dynamic>):String
	{
		var currentLang = GameData.lang;
		if (_loadedLang != currentLang)
			load(currentLang);

		var text = _strings.exists(key) ? _strings.get(key) : key;
		if (args != null)
		{
			for (i in 0...args.length)
				text = StringTools.replace(text, '{$i}', Std.string(args[i]));
		}
		return text;
	}
}
