package states;

import backend.CrashHandler.CrashInfo;
import backend.utils.UIUtils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.ui.FlxUIButton;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import lime.app.Application;
import lime.system.Clipboard;
import objects.ui.UIWrapper;

class CrashState extends FlxState {
	var info:CrashInfo;
	var copyBtn:FlxUIButton;

	public function new(info:CrashInfo) {
		super();
		this.info = info;
	}

	override function create():Void {
		super.create();

		FlxG.mouse.visible = true;
		FlxG.sound.music?.stop();

		var title:FlxText = new FlxText(0, 0, -1, "An error occured.", 20);
		title.color = FlxColor.RED;

		var description:FlxText = new FlxText(0, 0, -1, info.message, 14);
		description.color = FlxColor.WHITE;

		var stackText:FlxText = new FlxText(0, 0, -1, info.stack, 8);
		stackText.color = FlxColor.GRAY;
		stackText.wordWrap = true;

		var ui:UIWrapper = new UIWrapper();
		ui.column(10, 0, {hAlign: CENTER}, () -> {
			ui.item(title);
			ui.item(description);
			ui.item(stackText);
			ui.row(6, 0, () -> {
				ui.item(UIUtils.makeButton(100, 'Close', closeGame));
				copyBtn = UIUtils.makeButton(140, 'Copy to clipboard', copyToClipboard);
				ui.item(copyBtn);
			});
		});
		ui.screenCenter();
		add(ui);
	}

	function closeGame():Void {
		Sys.exit(1);
	}

	function copyToClipboard():Void {
		Clipboard.text = info.report;
		copyBtn.label.text = 'Copied';
	}
}
