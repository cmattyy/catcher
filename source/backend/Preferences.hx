package backend;

import flixel.FlxG;

typedef PreferencesData = {
	videoBackgrounds:Bool,
	framerate:Int,
	providers:Array<String>
}

// simple wrapper for flxg.save.data
class Preferences {
	public static final defaults:PreferencesData = {
		videoBackgrounds: true,
		framerate: 60,
		providers: []
	};

	public static var data(get, never):PreferencesData;

	public static function save() {
		FlxG.save.flush();
	}

	public static function reset(?field:String) {
		for (name in (field != null ? [field] : Reflect.fields(defaults)))
			Reflect.setField(FlxG.save.data, name, copyValue(Reflect.field(defaults, name)));

		save();
	}

	static function get_data():PreferencesData {
		fill();
		return cast FlxG.save.data;
	}

	static function fill() {
		for (name in Reflect.fields(defaults))
			if (Reflect.field(FlxG.save.data, name) == null)
				Reflect.setField(FlxG.save.data, name, copyValue(Reflect.field(defaults, name)));
	}

	static function copyValue(value:Dynamic):Dynamic {
		return Std.isOfType(value, Array) ? (value : Array<Dynamic>).copy() : value;
	}
}
