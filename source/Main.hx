package;

import backend.Conductor;
import backend.Paths;
import backend.plugins.FPSCounter;
import backend.plugins.StateManager;
import backend.utils.Callbacks.CallbackManager;
import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxSprite;
import flixel.system.FlxAssets;
import openfl.display.Sprite;
import states.PlayState;
import states.SongSelectState;

class Main extends Sprite {
	public static var conductor:Conductor = new Conductor();
	public static var fpsCounter:FPSCounter;
	public static var stateManager:StateManager;

	public function new() {
		super();

		// FlxAssets.FONT_DEFAULT = FlxAssets.FONT_DEBUGGER;
		// FlxSprite.defaultAntialiasing = true;
		var game = new FlxGame(1280, 720, SongSelectState);

		FlxG.plugins.drawOnTop = true;
		stateManager = FlxG.plugins.addPlugin(new StateManager());
		fpsCounter = FlxG.plugins.addPlugin(new FPSCounter());
		FlxG.plugins.addPlugin(new CallbackManager());

		addChild(game);

		FlxG.fixedTimestep = false;
		FlxG.autoPause = false;

		stateManager.init();
		fpsCounter.init();
	}
}
