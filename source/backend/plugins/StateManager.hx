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

class StateManager extends FlxBasic {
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
		if (busy)
			return;
		busy = true;
		instance.close(() -> FlxG.switchState(() -> state()));
	}

	function onSwitched() {
		overlayCamera = new FlxCamera();
		overlayCamera.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(overlayCamera, false);
		group.cameras = [overlayCamera];

		if (!busy)
			return;
		open(() -> {
			group.forEach(b -> b.destroy());
			group.clear();
			transition = null;
			busy = false;
		});
	}

	function close(done:Void->Void) {
		transition = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK, true, 'statemanager:transition');
		transition.scrollFactor.set();
		transition.scale.y = 0;
		group.add(transition);
		FlxTween.tween(transition.scale, {y: 1}, 0.8, {
			ease: FlxEase.expoInOut,
			onComplete: _ -> FlxTimer.wait(0.2, () -> done())
		});
	}

	function open(done:Void->Void) {
		var transitionHeight:Int = Std.int(FlxG.height / 2);

		var top:FlxSprite = new FlxSprite(0, 0).makeGraphic(FlxG.width, transitionHeight, FlxColor.BLACK, true, 'statemanager:top');
		var bottom:FlxSprite = new FlxSprite(0, transitionHeight).makeGraphic(FlxG.width, transitionHeight, FlxColor.BLACK, true, 'statemanager:bottom');
		top.scrollFactor.set();
		bottom.scrollFactor.set();

		group.remove(transition, true);
		transition.destroy();
		group.add(top);
		group.add(bottom);

		FlxTween.tween(top, {y: -top.height}, 0.8, {ease: FlxEase.expoInOut});
		FlxTween.tween(bottom, {y: FlxG.height}, 0.8, {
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
