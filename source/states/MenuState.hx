package states;

import backend.plugins.StateManager;
import backend.utils.Utils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import objects.Checkerboard;

typedef MenuOptions = {
	label:String,
	callback:Void->Void
}

class MenuState extends FlxState {
	var options:Array<MenuOptions> = [];
	var texts:Array<FlxText> = [];

	var selectedIndex:Int = 0;

	var highlightSprite:FlxSprite;

	override function create() {
		super.create();

		Utils.mouseLock(false);
		Utils.setVolumeControl(true);

		options = [
			{label: "Play", callback: playGame},
			{label: "Browse", callback: openBrowse},
			{label: "Settings", callback: openSettings},
			{label: "Exit", callback: exitGame},
		];

		add(new Checkerboard());

		highlightSprite = new FlxSprite().makeGraphic(12, 1);
		highlightSprite.origin.set();
		add(highlightSprite);

		for (option in options) {
			var text:FlxText = new FlxText(0, 0, 200, option.label, 26);
			add(text);

			texts.push(text);
		}
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		var selectedText:FlxText = texts[selectedIndex];
		if (selectedText != null) {
			highlightSprite.scale.y = selectedText.height;
			highlightSprite.setPosition(60, FlxMath.lerp(highlightSprite.y, selectedText.y, elapsed * 12),);
		}

		for (index => option in options) {
			var text:FlxText = texts[index];
			var hovered:Bool = FlxG.mouse.overlaps(text);

			text.setPosition(FlxMath.lerp(text.x, index == selectedIndex ? 90 : 70, elapsed * 12), (FlxG.height / 2) + 100 + (text.height + 20) * index);

			text.alpha = 0.5;
			text.color = FlxColor.WHITE;

			if (index == selectedIndex) {
				text.alpha = 1;
				text.color = FlxColor.CYAN;

				if (hovered && FlxG.mouse.justPressed)
					option.callback();
			} else if (hovered) {
				selectedIndex = index;
			}
		}
	}

	function openSettings() {
		StateManager.switchTo(() -> new states.settings.SettingsState());
	}

	function openBrowse() {
		StateManager.switchTo(() -> new BrowseState());
	}

	function playGame() {
		StateManager.switchTo(() -> new SongSelectState());
	}

	function exitGame() {
		Sys.exit(0);
	}
}
