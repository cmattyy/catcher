package states.settings;

import backend.plugins.StateManager;
import backend.providers.Database;
import backend.utils.UIUtils;
import backend.utils.Utils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxInputText;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import objects.Checkerboard;
import objects.ui.UIWrapper;
import states.settings.SettingsState.SettingItem;
import substates.DialogSubstate;

typedef DBProviderItemData = {
	provider:TrackedProvider,
	persist:Bool
}

class DatabaseProviderState extends FlxState {
	static inline var DEFAULT_TIP:String = 'Escape: back';

	var headerUi:UIWrapper;
	var itemsUi:UIWrapper;

	var tipText:FlxText;

	override function create() {
		super.create();

		Utils.mouseLock(false);
		Utils.setVolumeControl(true);

		add(new Checkerboard());

		headerUi = new UIWrapper(60, 40);
		headerUi.row(30, 0, {vAlign: CENTER}, () -> {
			headerUi.item(new FlxText(0, 0, -1, 'Database Providers', 20));
			headerUi.item(UIUtils.makeButton(80, 'Add provider', promptURL));
		});
		add(headerUi);

		tipText = new FlxText(20, 0, -1, DEFAULT_TIP, 8);
		tipText.y = FlxG.height - tipText.height - 20;
		add(tipText);

		loadItems();
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE)
			StateManager.switchTo(() -> new SettingsState());
	}

	function loadItems() {
		if (itemsUi != null) {
			remove(itemsUi);
			itemsUi.destroy();
		}

		itemsUi = new UIWrapper(60, 110);
		itemsUi.column(10, () -> {
			for (data in getItems())
				itemsUi.item(new ProviderItem(data, () -> removeProvider(data)));
		});
		add(itemsUi);
	}

	function getItems():Array<DBProviderItemData> {
		return [
			for (provider in Database.activeProviders)
				{provider: provider, persist: Database.isOfficial(provider)}
		];
	}

	function promptURL() {
		openSubState(new DialogSubstate('Add provider', 'Enter the provider\'s index.json URL.', {
			input: true,
			buttons: [
				{
					label: 'Next',
					callback: url -> {
						url = StringTools.trim(url);
						if (url != '')
							confirmTrust(url);
					}
				},
				{label: 'Cancel'}
			]
		}));
	}

	function confirmTrust(url:String) {
		openSubState(new DialogSubstate('Information',
			'Please make sure you trust this provider! Unofficial providers might have unverified contents by catcher developers.', {
				buttons: [{label: 'OK', callback: _ -> addProvider(url)}, {label: 'Cancel'}]
			}));
	}

	function addProvider(url:String) {
		tipText.text = 'Loading provider...';

		Database.addProvider(url, (id, _) -> {
			tipText.text = 'Added provider: $id';
			loadItems();
		}, error -> tipText.text = 'Failed to add provider: $error');
	}

	function removeProvider(data:DBProviderItemData) {
		if (!Database.removeProvider(data.provider))
			return;

		tipText.text = 'Removed ${data.provider.data.provider.name}.';
		loadItems();
	}
}

class ProviderItem extends FlxSpriteGroup {
	static inline var WIDTH:Int = 540;
	static inline var CONTROLS_WIDTH:Int = 80;

	var bg:FlxSprite;
	var ui:UIWrapper;

	var nameText:FlxText;
	var descText:FlxText;

	public function new(data:DBProviderItemData, onRemove:Void->Void) {
		super();

		var info:ProviderInfo = data.provider.data.provider;

		nameText = new FlxText(0, 0, WIDTH - CONTROLS_WIDTH, '${info.name} v${info.version}', 14);
		descText = new FlxText(0, 0, WIDTH - CONTROLS_WIDTH, info.description, 10);
		descText.color = FlxColor.GRAY;

		var control:FlxSprite = data.persist ? makeOfficialLabel() : UIUtils.makeButton(60, 'Remove', onRemove);

		ui = new UIWrapper();
		ui.column(8, 10, () -> {
			ui.row(0, 0, {vAlign: CENTER}, () -> {
				ui.column(2, () -> {
					ui.item(nameText);
					ui.item(descText);
				});
				ui.item(control);
			});
		});

		bg = new FlxSprite().makeGraphic(Std.int(ui.width), Std.int(ui.height));
		bg.alpha = 0.08;

		add(bg);
		add(ui);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);
		bg.alpha = FlxG.mouse.overlaps(this) ? 0.16 : 0.08;
	}

	function makeOfficialLabel():FlxText {
		var label:FlxText = new FlxText(0, 0, 60, 'Official', 10);
		label.alignment = CENTER;
		label.color = FlxColor.GRAY;
		return label;
	}
}
