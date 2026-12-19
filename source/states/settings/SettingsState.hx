package states.settings;

import backend.Preferences;
import backend.plugins.StateManager;
import backend.utils.UIUtils;
import backend.utils.Utils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.ui.FlxUIButton;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxMath;
import flixel.text.FlxInputText;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import objects.Checkerboard;
import objects.ui.UIWrapper;
import states.MenuState;

typedef SettingTab = {
	label:String,
	children:Array<SettingsTabChild>
}

typedef SettingsTabChild = {
	label:String,
	description:String,
	type:SettingItemType,
	?saveField:String, // field in preferneces.data
	?defaultValue:Dynamic,
	?min:Float,
	?max:Float,
	?step:Float,
	?options:Array<Dynamic>,
	?callback:Dynamic->Void
}

enum SettingItemType {
	INTEGER;
	FLOAT;
	STRING;
	ARRAY;
	STRING_ARRAY; // editable strings
	BOOL;
	BUTTON;
}

class SettingsState extends FlxState {
	var tabs:Array<SettingTab> = [];
	var tabTexts:Array<FlxText> = [];
	var tabUi:UIWrapper;

	var itemsUi:UIWrapper;
	var items:Array<SettingItem> = [];

	var tabIndex:Int = 0;

	var tipText:FlxText;

	override function create() {
		super.create();

		Utils.mouseLock(false);
		Utils.setVolumeControl(true);

		tabs = [
			{
				label: 'Gameplay',
				children: [
					{
						label: 'Video backgrounds',
						description: 'Display video on songs that has it.',
						type: BOOL,
						saveField: 'videoBackgrounds',
						defaultValue: true
					}
				]
			},
			{
				label: 'Video',
				children: [
					{
						label: 'Framerate',
						description: 'Maximum frames per second.',
						type: ARRAY,
						saveField: 'framerate',
						defaultValue: 60,
						options: [30, 60, 120, 144, 240],
						callback: value -> FlxG.updateFramerate = FlxG.drawFramerate = value
					}
				]
			},
			{
				label: 'Songs',
				children: [
					{
						label: 'Database providers',
						description: 'Manage song databases and their providers.',
						type: BUTTON,
						callback: _ -> StateManager.switchTo(() -> new DatabaseProviderState())
					}
				]
			}
		];

		add(new Checkerboard());

		tabUi = new UIWrapper(60, 40);
		tabUi.row(30, () -> {
			for (tab in tabs)
				tabTexts.push(tabUi.item(new FlxText(0, 0, -1, tab.label, 20)));
		});
		add(tabUi);

		tipText = new FlxText(20, 0, -1, 'Escape: back', 8);
		tipText.y = FlxG.height - tipText.height - 20;
		add(tipText);

		loadTab(0);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		for (index => text in tabTexts) {
			var active:Bool = index == tabIndex;

			text.alpha = active ? 1 : 0.5;
			text.color = active ? FlxColor.CYAN : FlxColor.WHITE;

			if (!active && FlxG.mouse.justPressed && FlxG.mouse.overlaps(text)) {
				loadTab(index);
				return;
			}
		}

		if (FlxG.keys.justPressed.ESCAPE && !isTyping())
			StateManager.switchTo(() -> new MenuState());
	}

	function loadTab(index:Int) {
		tabIndex = index;
		items = [];

		if (itemsUi != null) {
			remove(itemsUi);
			itemsUi.destroy();
		}

		itemsUi = new UIWrapper(60, 110);
		itemsUi.column(10, () -> {
			for (child in tabs[tabIndex].children) {
				var item:SettingItem = new SettingItem(child);
				item.onResize = itemsUi.refresh;
				items.push(itemsUi.item(item));
			}
		});
		add(itemsUi);
	}

	function isTyping():Bool {
		for (item in items)
			if (item.typing)
				return true;

		return false;
	}
}

class SettingItem extends FlxSpriteGroup {
	static inline var WIDTH:Int = 540;
	static inline var VALUE_WIDTH:Int = 100;
	static inline var CONTROLS_WIDTH:Int = 152;

	public var typing(get, never):Bool;
	public var onResize:Void->Void;

	var child:SettingsTabChild;

	var bg:FlxSprite;
	var ui:UIWrapper;

	var nameText:FlxText;
	var descText:FlxText;
	var valueText:FlxText;
	var toggle:FlxUIButton;
	var editor:StringArrayEditor;

	public function new(child:SettingsTabChild) {
		super();

		this.child = child;

		var isList:Bool = child.type == STRING_ARRAY;
		var textWidth:Int = isList ? WIDTH : WIDTH - CONTROLS_WIDTH;

		nameText = new FlxText(0, 0, textWidth, child.label, 14);
		descText = new FlxText(0, 0, textWidth, child.description, 10);
		descText.color = FlxColor.GRAY;

		valueText = new FlxText(0, 0, VALUE_WIDTH, '', 14);
		valueText.alignment = CENTER;

		if (isList) {
			var saved:Array<String> = getValue();
			var values:Array<String> = saved ?? [];

			editor = new StringArrayEditor(values.copy(), list -> save(list.copy()));
			editor.onResize = () -> {
				ui.refresh();
				resize();

				if (onResize != null)
					onResize();
			};
		}

		ui = new UIWrapper();
		ui.column(8, 10, () -> {
			ui.row(0, 0, {vAlign: CENTER}, () -> {
				ui.column(2, () -> {
					ui.item(nameText);
					ui.item(descText);
				});

				if (child.type == BOOL) {
					toggle = UIUtils.makeButton(40, '', () -> change(1));
					ui.item(toggle);
				} else if (!isList && child.type != BUTTON) {
					ui.row(6, 0, {vAlign: CENTER}, () -> {
						ui.item(UIUtils.makeButton(20, '<', () -> change(-1)));
						ui.item(valueText);
						ui.item(UIUtils.makeButton(20, '>', () -> change(1)));
					});
				}
			});

			if (isList)
				ui.item(editor);
		});

		bg = new FlxSprite().makeGraphic(1, 1);
		bg.alpha = 0.08;

		add(bg);
		add(ui);

		resize();
		refreshValue();
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		var hovered:Bool = FlxG.mouse.overlaps(this);
		bg.alpha = hovered ? 0.16 : 0.08;

		if (child.type == BUTTON && hovered && FlxG.mouse.justPressed) {
			if (child.callback != null)
				child.callback(null);
		}
	}

	function change(direction:Int) {
		var current:Dynamic = getValue();
		var step:Float = child.step ?? 1;

		switch (child.type) {
			case INTEGER:
				var next:Int = Std.int(current ?? 0) + Std.int(step) * direction;
				current = Std.int(FlxMath.bound(next, child.min, child.max));
			case FLOAT:
				var next:Float = (current ?? 0.0) + step * direction;
				current = FlxMath.roundDecimal(FlxMath.bound(next, child.min, child.max), 3);
			case BOOL:
				current = !(current ?? false);
			case STRING, ARRAY:
				if (child.options == null || child.options.length == 0)
					return;

				var index:Int = child.options.indexOf(current);
				index = (index + direction + child.options.length) % child.options.length;
				current = child.options[index];
			default:
				return;
		}

		save(current);
		refreshValue();
	}

	function resize() {
		bg.makeGraphic(Std.int(ui.width), Std.int(ui.height));
	}

	function getValue():Dynamic {
		if (child.saveField == null)
			return child.defaultValue;

		return Reflect.field(Preferences.data, child.saveField) ?? child.defaultValue;
	}


	function save(value:Dynamic) {
		if (child.saveField != null) {
			Reflect.setField(Preferences.data, child.saveField, value);
			Preferences.save();
		}

		if (child.callback != null)
			child.callback(value);
	}

	function refreshValue() {
		if (child.type == BUTTON)
			return;

		if (child.type == BOOL) {
			toggle.label.text = getValue() == true ? 'ON' : 'OFF';
			return;
		}

		valueText.text = Std.string(getValue());
	}

	function get_typing():Bool {
		return editor != null && editor.typing;
	}
}

class StringArrayEditor extends UIWrapper {
	public var typing(get, never):Bool;
	public var onResize:Void->Void;

	var values:Array<String>;
	var onChange:Array<String>->Void;

	var inputs:Array<FlxInputText> = [];
	var _dirty:Bool = false;

	public function new(values:Array<String>, onChange:Array<String>->Void) {
		super();

		this.values = values;
		this.onChange = onChange;

		build();
	}

	override function update(elapsed:Float) {
		if (_dirty) {
			_dirty = false;
			build();

			if (onResize != null)
				onResize();
		}

		super.update(elapsed);

		var changed:Bool = false;
		for (index => input in inputs) {
			if (values[index] == input.text)
				continue;

			values[index] = input.text;
			changed = true;
		}

		if (changed)
			onChange(values);
	}

	function build() {
		var old:Array<FlxSprite> = root.members.copy();
		root.clear();

		for (object in old)
			if (object != null)
				object.destroy();

		inputs = [];

		column(6, () -> {
			for (index => value in values) {
				row(8, 0, {vAlign: CENTER}, () -> {
					inputs.push(item(new FlxInputText(0, 0, 240, value, 14, 0xFFFFFFFF, 0xFF303030)));
					item(UIUtils.makeButton(20, '-', () -> removeValue(index)));
				});
			}

			item(UIUtils.makeButton(20, '+', addValue));
		});
	}

	function removeValue(index:Int) {
		values.splice(index, 1);
		_dirty = true;
		onChange(values);
	}

	function addValue() {
		values.push('');
		_dirty = true;
		onChange(values);
	}

	function get_typing():Bool {
		for (input in inputs)
			if (input.hasFocus)
				return true;

		return false;
	}
}
