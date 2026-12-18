package substates;

import backend.utils.UIUtils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxInputText;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import objects.ui.UIWrapper;

typedef DialogButton = {
	label:String,
	?callback:String->Void
}

typedef DialogOptions = {
	?buttons:Array<DialogButton>,
	?input:Bool
}

class DialogSubstate extends FlxSubState {
	static inline var WIDTH:Int = 360;
	static inline var PADDING:Int = 16;

	var title:String;
	var message:String;
	var buttons:Array<DialogButton>;
	var withInput:Bool;

	var ui:UIWrapper;
	var input:FlxInputText;

	public function new(title:String, message:String, ?options:DialogOptions) {
		super();

		this.title = title;
		this.message = message;
		this.buttons = options?.buttons ?? [{label: 'OK'}];
		this.withInput = options?.input ?? false;
	}

	override function create() {
		super.create();

		var dim:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		dim.alpha = 0.6;
		add(dim);

		var titleText:FlxText = new FlxText(0, 0, WIDTH - PADDING * 2, title, 14);
		var messageText:FlxText = new FlxText(0, 0, WIDTH - PADDING * 2, message, 10);
		messageText.color = FlxColor.GRAY;

		ui = new UIWrapper();
		ui.column(10, PADDING, () -> {
			ui.item(titleText);
			ui.item(messageText);

			if (withInput) {
				input = new FlxInputText(0, 0, WIDTH - PADDING * 2, '', 14, 0xFFFFFFFF, 0xFF303030);
				ui.item(input);
			}

			ui.row(8, 0, () -> {
				for (button in buttons)
					ui.item(UIUtils.makeButton(60, button.label, () -> press(button)));
			});
		});

		var box:FlxSprite = new FlxSprite().makeGraphic(WIDTH, Std.int(ui.height), 0xFF202020);
		box.screenCenter();
		add(box);

		ui.x = box.x;
		ui.y = box.y;
		ui.refresh();
		add(ui);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE)
			close();
		else if (FlxG.keys.justPressed.ENTER)
			press(buttons[0]);
	}

	function press(button:DialogButton) {
		var text:String = input?.text ?? '';

		// close first so the callback can open another dialog
		close();

		if (button.callback != null)
			button.callback(text);
	}
}
