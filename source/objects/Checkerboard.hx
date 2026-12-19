package objects;

import flixel.FlxG;
import flixel.FlxStrip;
import flixel.addons.display.FlxGridOverlay;
import flixel.util.FlxColor;

// didn't use flxbackdrop cuz it doesn't support rotation.
class Checkerboard extends FlxStrip {
	public var deltaX:Float;
	public var deltaY:Float;

	var tileSize:Int;
	var size:Float;

	var scrollX:Float = 0;
	var scrollY:Float = 0;

	public function new(deltaX:Float = -20, deltaY:Float = -20, angle:Float = -10, cellSize:Int = 64, color1:FlxColor = 0xFF101010, color2:FlxColor = 0xFF161616) {
		super(0, 0);
		this.deltaX = deltaX;
		this.deltaY = deltaY;

		tileSize = cellSize * 2;
		loadGraphic(FlxGridOverlay.createGrid(cellSize, cellSize, tileSize, tileSize, true, color1, color2));
		repeat = true;
		scrollFactor.set();

		size = Math.sqrt(FlxG.width * FlxG.width + FlxG.height * FlxG.height);

		buildQuad(angle);
		updateUVs();
	}

	function buildQuad(angle:Float) {
		var cos:Float = Math.cos(angle * Math.PI / 180);
		var sin:Float = Math.sin(angle * Math.PI / 180);

		var cornersX:Array<Float> = [-1, 1, 1, -1];
		var cornersY:Array<Float> = [-1, -1, 1, 1];

		for (i in 0...4) {
			var px:Float = cornersX[i] * size / 2;
			var py:Float = cornersY[i] * size / 2;

			vertices.push(FlxG.width / 2 + px * cos - py * sin);
			vertices.push(FlxG.height / 2 + px * sin + py * cos);

			uvtData.push(0);
			uvtData.push(0);
		}

		for (i in [0, 1, 2, 0, 2, 3])
			indices.push(i);
	}

	function updateUVs() {
		var left:Float = scrollX / tileSize;
		var top:Float = scrollY / tileSize;
		var right:Float = left + size / tileSize;
		var bottom:Float = top + size / tileSize;

		uvtData[0] = left;
		uvtData[1] = top;
		uvtData[2] = right;
		uvtData[3] = top;
		uvtData[4] = right;
		uvtData[5] = bottom;
		uvtData[6] = left;
		uvtData[7] = bottom;
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (deltaX == 0 && deltaY == 0)
			return;

		scrollX -= deltaX * elapsed;
		scrollY -= deltaY * elapsed;
		updateUVs();
	}
}