package backend.utils;

import flixel.tweens.FlxEase;

class Eases {
	public static final list:Array<{name:String, func:Float->Float}> = [
		{name: "linear", func: FlxEase.linear},
		{name: "quadIn", func: FlxEase.quadIn},
		{name: "quadOut", func: FlxEase.quadOut},
		{name: "quadInOut", func: FlxEase.quadInOut},
		{name: "cubeIn", func: FlxEase.cubeIn},
		{name: "cubeOut", func: FlxEase.cubeOut},
		{name: "cubeInOut", func: FlxEase.cubeInOut},
		{name: "sineIn", func: FlxEase.sineIn},
		{name: "sineOut", func: FlxEase.sineOut},
		{name: "sineInOut", func: FlxEase.sineInOut},
		{name: "circIn", func: FlxEase.circIn},
		{name: "circOut", func: FlxEase.circOut},
		{name: "circInOut", func: FlxEase.circInOut},
		{name: "expoIn", func: FlxEase.expoIn},
		{name: "expoOut", func: FlxEase.expoOut},
		{name: "expoInOut", func: FlxEase.expoInOut},
		{name: "smoothStepIn", func: FlxEase.smoothStepIn},
		{name: "smoothStepOut", func: FlxEase.smoothStepOut},
		{name: "smoothStepInOut", func: FlxEase.smoothStepInOut},
		{name: "bounceIn", func: FlxEase.bounceIn},
		{name: "bounceOut", func: FlxEase.bounceOut},
		{name: "bounceInOut", func: FlxEase.bounceInOut}
	];

	public static function get(name:String):Float->Float {
		for (ease in list) {
			if (ease.name == name)
				return ease.func;
		}

		return FlxEase.linear;
	}
}