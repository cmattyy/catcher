package backend.utils;

import flixel.addons.ui.FlxUIButton;
import flixel.util.FlxColor;

class UIUtils {
	public static function makeButton(width:Int, text:String, onClick:Void->Void):FlxUIButton {
		var button:FlxUIButton = new FlxUIButton(0, 0, text, onClick);
		button.color = 0xFF303030;
		button.label.color = FlxColor.WHITE;
		button.resize(width, 16);
		button.label.size = 8;
		return button;
	}
}
