package substates;

import backend.plugins.StateManager;
import backend.utils.Utils;
import flixel.FlxG;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.Lib;
import states.SongSelectState;

typedef PauseOption = {
	label:String,
	selectable:Bool,
	callback:Void->Void
}

class PauseSubState extends FlxSubState {
	var options:Array<PauseOption>;
	var texts:Array<FlxText> = [];

	public function new() {
		super(FlxColor.fromRGB(0, 0, 0, 160));
	}

	override public function create() {
		super.create();

		Utils.mouseLock(false);

		options = [
			{label: "options", selectable: false, callback: () -> {}},
			{label: "resume", selectable: true, callback: resumeGame},
			{label: "restart", selectable: true, callback: restartGame},
			{label: "exit", selectable: true, callback: exitGame}
		];

		for (i in 0...options.length) {
			var text = new FlxText(0, 0, 0, options[i].label, 32);
			text.x = FlxG.width * (i + 1) / (options.length + 1) - text.width / 2;
			text.y = FlxG.height / 2 - text.height / 2;
			add(text);
			texts.push(text);
		}
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE) {
			resumeGame();
			return;
		}

		for (i in 0...options.length) {
			if (!options[i].selectable) {
				texts[i].alpha = 0.4;
				continue;
			}
            texts[i].alpha = 1;

			if (FlxG.mouse.overlaps(texts[i])) {
				texts[i].alpha = 1;

				if (FlxG.mouse.justPressed) {
					options[i].callback();
					return;
				}
			} else {
				texts[i].alpha = 0.7;
			}
		}
	}

	function resumeGame() {
		Utils.mouseLock(true);
		close();
	}

	function restartGame() {
		FlxG.resetState();
	}

	function exitGame() {
		if (FlxG.sound.music != null)
			FlxG.sound.music.stop();

		StateManager.switchTo(() -> new SongSelectState());
	}
}
