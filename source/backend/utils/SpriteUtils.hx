package backend.utils;

import flixel.FlxSprite;
import openfl.display.BitmapData;
import openfl.filters.BlurFilter;
import openfl.geom.Matrix;
import openfl.geom.Point;

class SpriteUtils {
	public static function downscale(sprite:FlxSprite, factor:Int = 4) {
		var src:BitmapData = sprite.pixels;
		var bmp:BitmapData = new BitmapData(Math.ceil(src.width / factor), Math.ceil(src.height / factor), true, 0);
		var matrix:Matrix = new Matrix();
		matrix.scale(1 / factor, 1 / factor);
		bmp.draw(src, matrix, null, null, null, true);

		sprite.pixels = bmp;
		sprite.scale.set(factor, factor);
		sprite.updateHitbox();
		sprite.antialiasing = true;
	}

	public static function blur(sprite:FlxSprite, amount:Float = 2, quality:Int = 1) {
		var bmp:BitmapData = sprite.pixels.clone();
		bmp.applyFilter(bmp, bmp.rect, new Point(), new BlurFilter(amount, amount, quality));
		sprite.pixels = bmp;
	}
}