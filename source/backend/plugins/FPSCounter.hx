package backend.plugins;

import backend.utils.Utils;
import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import haxe.Timer;
import openfl.system.System;

class FPSCounter extends FlxBasic
{
	var stats:FlxText;
	var devLabel:FlxText;

	var drawables:Array<FlxSprite> = [];

    var frames:Array<Float> = [];
    var timer:Float = 0;

    var overlayCamera:FlxCamera;

    public function new() {
        super();
		stats = new FlxText(10, 10, -1, "", 8);
		drawables.push(stats);

		devLabel = new FlxText(0, 10, -1, '', 8);
		devLabel.alpha = 0.2;
		drawables.push(devLabel);
    }
    
    public function init() {
        FlxG.signals.postStateSwitch.add(setupCamera);
        setupCamera();
    }

    function setupCamera():Void {
        overlayCamera = new FlxCamera();
        overlayCamera.bgColor = FlxColor.TRANSPARENT;
        FlxG.cameras.add(overlayCamera, false);
		for (obj in drawables) {
			obj.cameras = [overlayCamera];
		}
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        var now:Float = Timer.stamp();

        while (frames.length > 0 && now - frames[0] > 1)
            frames.shift();

        timer += elapsed;

        if (timer > 0.25) {
            var memory:Float = System.totalMemory / 1024 / 1024;
            var fps:Int = frames.length;

			stats.text = '$fps fps | ${Math.round(memory * 100) / 100} MB | ${Utils.getPlatform()} - ${Utils.getSystemName()}';
            timer = 0;
        }
		devLabel.text = 'catcher v${Game.VERSION} api ${Game.API_LEVEL}, this is a dev build and not final.';
		devLabel.screenCenter(X);
    }

    override public function draw()
    {
        super.draw();

        frames.push(Timer.stamp());

		for (obj in drawables) {
			obj.draw();
		}
    }

    override public function destroy()
    {
		for (obj in drawables) {
			obj.destroy();
		}
        frames = null;

        super.destroy();
    }
}