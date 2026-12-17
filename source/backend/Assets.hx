package backend;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import openfl.display.BitmapData;
import openfl.media.Sound;

class Assets {
	static var cachedAudios:Map<String, Sound> = [];
	static var cachedImages:Map<String, FlxGraphic> = [];

	public static function externalImage(path:String):FlxGraphic {
		return _getImage(path);
	}

	public static function image(key:String):FlxGraphic {
		return _getImage(Paths.image(key));
	}

	public static function sound(key:String):Sound {
		return _getAudio(Paths.sound(key));
	}

	public static function song(songId:String):Sound {
		return _getAudio(Paths.song(songId) + '/audio.ogg');
	}

	public static function clear() {
		for (graphic in cachedImages)
			FlxG.bitmap.remove(graphic);

		for (audio in cachedAudios.keys())
			cachedAudios.get(audio)?.close();

		cachedImages.clear();
		cachedAudios.clear();
	}

	static function _getImage(path:String):FlxGraphic {
		if (cachedImages.exists(path))
			return cachedImages.get(path);

		if (!Paths.isValidFile(path))
			return null;

		var bitmap:BitmapData = BitmapData.fromFile(path);
		var graphic:FlxGraphic = FlxGraphic.fromBitmapData(bitmap);
		graphic.persist = true;
		cachedImages.set(path, graphic);

		return graphic;
	}

	static function _getAudio(path:String):Sound {
		if (cachedAudios.exists(path))
			return cachedAudios.get(path);

		if (!Paths.isValidFile(path))
			return null;

		var sound:Sound = Sound.fromFile(path);
		cachedAudios.set(path, sound);

		return sound;
	}
}
