package backend.utils;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;

typedef CallbackEntry = {
	object:FlxSprite,
	trigger:FlxSprite->Bool,
	callback:Void->Void
}

class Callbacks {
	public static function onClick(object:FlxSprite, callback:Void->Void) {
		CallbackManager.instance.track(object, clicked, callback);
	}

	public static function remove(object:FlxSprite) {
		CallbackManager.instance.untrack(object);
	}

	static function clicked(object:FlxSprite):Bool {
		return FlxG.mouse.justPressed && FlxG.mouse.overlaps(object, object.camera);
	}
}

class CallbackManager extends FlxBasic {
	public static var instance:CallbackManager;

	var entries:Array<CallbackEntry> = [];

	public function new() {
		super();
		instance = this;
		FlxG.signals.preStateSwitch.add(clear);
	}

	public function track(object:FlxSprite, trigger:FlxSprite->Bool, callback:Void->Void) {
		entries.push({object: object, trigger: trigger, callback: callback});
	}

	public function untrack(object:FlxSprite) {
		entries = entries.filter(entry -> entry.object != object);
	}

	public function clear() {
		entries = [];
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		for (entry in entries.copy()) {
			var object = entry.object;

			if (entries.indexOf(entry) == -1 || !object.exists || !object.visible)
				continue;

			if (entry.trigger(object))
				entry.callback();
		}
	}
}