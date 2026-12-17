package backend.plugins;

import backend.utils.Utils;
import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import haxe.Timer;
import openfl.system.System;

class FPSCounter extends FlxBasic
{
    var text:FlxText;
    var frames:Array<Float> = [];
    var timer:Float = 0;

    var overlayCamera:FlxCamera;

    public function new() {
        super();
        text = new FlxText(10, 10, 0, "", 8);
        text.scrollFactor.set();
        text.cameras = [overlayCamera];
    }
    
    public function init() {
        FlxG.signals.postStateSwitch.add(setupCamera);
        setupCamera();
    }

    function setupCamera():Void {
        overlayCamera = new FlxCamera();
        overlayCamera.bgColor = FlxColor.TRANSPARENT;
        FlxG.cameras.add(overlayCamera, false);
        text.cameras = [overlayCamera];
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

            text.text = '$fps fps | ${Math.round(memory * 100) / 100} MB | ${Utils.getPlatform()} - ${Utils.getSystemName()}';
            timer = 0;
        }
    }

    override public function draw()
    {
        super.draw();

        frames.push(Timer.stamp());

        text.draw();
    }

    override public function destroy()
    {
        text.destroy();
        text = null;
        frames = null;

        super.destroy();
    }
}