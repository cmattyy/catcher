package;

import backend.Conductor;
import backend.CrashHandler;
import backend.plugins.FPSCounter;
import backend.plugins.StateManager;
import backend.providers.Database;
import backend.utils.Callbacks.CallbackManager;
import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.CrashState;

class Main extends Sprite {
	public static var conductor:Conductor = new Conductor();
	public static var fpsCounter:FPSCounter;
	public static var stateManager:StateManager;

	public function new() {
		super();

		// FlxAssets.FONT_DEFAULT = FlxAssets.FONT_DEBUGGER;
		// FlxSprite.defaultAntialiasing = true;
		var game = new FlxGame(1280, 720, states.MenuState, 60, 60, true);

		FlxG.plugins.drawOnTop = true;
		stateManager = FlxG.plugins.addPlugin(new StateManager());
		fpsCounter = FlxG.plugins.addPlugin(new FPSCounter());
		FlxG.plugins.addPlugin(new CallbackManager());

		addChild(game);

		FlxG.fixedTimestep = false;
		FlxG.autoPause = false;

		stateManager.init();
		fpsCounter.init();
		Database.init();
		CrashHandler.init();
		CrashHandler.onCrash.add((info:CrashInfo) -> FlxG.switchState(() -> new CrashState(info)));
	}
}
