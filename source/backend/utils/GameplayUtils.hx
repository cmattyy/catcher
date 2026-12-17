package backend.utils;

import flixel.math.FlxMath;

class GameplayUtils {
    public static function getSpawnWindow(scrollSpeed:Float):Float {
		return Constants.NOTE_SPAWN_WINDOW / scrollSpeed;
	}
}