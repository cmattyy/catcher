package backend.plugins;

import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

class StateManager extends FlxBasic
{
	public static var instance:StateManager;
	public static var busy:Bool = false;

	var overlayCamera:FlxCamera;
	var group:FlxGroup = new FlxGroup();
	var transition:FlxSprite;

    public function new() {
        super();
        instance = this;
    }

	public function init() {
		FlxG.signals.postStateSwitch.add(onSwitched);
		onSwitched();
	}

    public static function switchTo(state:Void->FlxState) {
        if (busy) return;
        busy = true;
        instance.animate(true, () -> FlxG.switchState(() -> state()));
    }

	function onSwitched() {
		overlayCamera = new FlxCamera();
		overlayCamera.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(overlayCamera, false);
		group.cameras = [overlayCamera];

		if (!busy) return;
		animate(false, () -> {
			group.forEach(b -> b.destroy());
			group.clear();
			transition = null;
			busy = false;
		});
	}

	function animate(closing:Bool, done:Void->Void) {
		if (closing) {
			transition = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK, true, 'statemanager:transition');
			transition.scrollFactor.set();
			transition.scale.y = 0;
			group.add(transition);
		}

		FlxTween.tween(transition.scale, {y: closing ? 1 : 0}, 0.8, {
			ease: FlxEase.expoInOut,
			onComplete: _ -> FlxTimer.wait(0.2, () -> done())
		});
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);
		group.update(elapsed);
	}

	override public function draw() {
		super.draw();
		group.draw();
	}
}