package states;

import backend.Paths;
import backend.plugins.StateManager;
import backend.providers.Database;
import backend.types.Chart;
import backend.utils.UIUtils;
import backend.utils.Utils;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.ui.FlxUIButton;
import flixel.group.FlxGroup;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxMath;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import objects.Checkerboard;
import objects.ui.UIWrapper;
import sys.FileSystem;

class BrowseState extends FlxState {
	static inline var DEFAULT_TIP:String = 'Escape: back';
	static inline var LIST_Y:Int = 110;
	static inline var LIST_BOTTOM:Int = 60;
	static inline var FADE_SIZE:Int = 30;

	var headerUi:UIWrapper;
	var tabTexts:Array<FlxText> = [];
	var listLayer:FlxGroup = new FlxGroup();
	var itemsUi:UIWrapper;
	var items:Array<BrowseItem> = [];

	var tasks:Map<String, DownloadTask> = [];

	var tabIndex:Int = 0;
	var loadId:Int = 0;

	var tipText:FlxText;

	override function create() {
		super.create();

		Utils.mouseLock(false);
		Utils.setVolumeControl(true);

		add(new Checkerboard());
		add(listLayer);

		headerUi = new UIWrapper(60, 40);
		headerUi.row(30, () -> {
			headerUi.item(new FlxText(0, 0, -1, 'Browse', 20));

			for (tracked in Database.activeProviders)
				tabTexts.push(headerUi.item(new FlxText(0, 0, -1, tracked.data.provider.name, 20)));
		});
		add(headerUi);

		tipText = new FlxText(20, 0, -1, DEFAULT_TIP, 8);
		tipText.y = FlxG.height - tipText.height - 20;
		add(tipText);

		if (Database.activeProviders.length == 0) {
			tipText.text = 'No providers loaded.';
			return;
		}

		loadProvider(0);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE) {
			StateManager.switchTo(() -> new MenuState());
			return;
		}

		for (index => text in tabTexts) {
			var active:Bool = index == tabIndex;

			text.alpha = active ? 1 : 0.5;
			text.color = active ? FlxColor.CYAN : FlxColor.WHITE;

			if (!active && FlxG.mouse.justPressed && FlxG.mouse.overlaps(text)) {
				loadProvider(index);
				return;
			}
		}

		if (itemsUi != null && FlxG.mouse.wheel != 0)
			scroll(FlxG.mouse.wheel * 40);
		updateFade();
	}

	function updateFade() {
		var bottomLimit:Float = FlxG.height - LIST_BOTTOM;

		for (item in items) {
			var topFade:Float = (item.y - (LIST_Y - FADE_SIZE)) / FADE_SIZE;
			var bottomFade:Float = (bottomLimit - (item.y + item.height)) / FADE_SIZE + 1;
			var fade:Float = FlxMath.bound(Math.min(topFade, bottomFade), 0, 1);

			item.setFade(fade);
			item.active = fade > 0.5;
		}
	}

	function scroll(amount:Float) {
		var minY:Float = Math.min(LIST_Y, FlxG.height - LIST_BOTTOM - itemsUi.height);

		itemsUi.y = FlxMath.bound(itemsUi.y + amount, minY, LIST_Y);
		itemsUi.refresh();
	}

	function loadProvider(index:Int) {
		tabIndex = index;
		clearItems();

		var id:Int = ++loadId;
		var tracked:TrackedProvider = Database.activeProviders[index];

		tipText.text = 'Loading songs...';

		Database.fetchSongs(tracked.data, charts -> {
			if (id != loadId)
				return;

			tipText.text = charts.length == 0 ? 'No songs in this provider.' : DEFAULT_TIP;
			buildItems(tracked.data, charts);
		}, error -> {
			if (id != loadId)
				return;

			tipText.text = 'Failed to load songs: $error';
		});
	}

	function buildItems(provider:DatabaseProvider, charts:Array<Chart>) {
		itemsUi = new UIWrapper(60, LIST_Y);
		itemsUi.column(10, () -> {
			for (index => chart in charts) {
				var songId:String = provider.songs[index];
				var installed:Bool = FileSystem.exists(Paths.song(songId));
				var item:BrowseItem = new BrowseItem(songId, chart, installed, item -> toggleDownload(item, provider));

				items.push(itemsUi.item(item));
			}
		});
		listLayer.add(itemsUi);

		updateFade();
	}

	function clearItems() {
		for (task in tasks)
			task.cancel();

		tasks.clear();
		items = [];

		if (itemsUi == null)
			return;

		listLayer.remove(itemsUi);
		itemsUi.destroy();
		itemsUi = null;
	}

	function toggleDownload(item:BrowseItem, provider:DatabaseProvider) {
		if (item.downloading) {
			tasks.get(item.songId)?.cancel();
			tasks.remove(item.songId);

			item.downloading = false;
			item.setStatus('Download');
			return;
		}

		if (item.installed)
			return;

		item.downloading = true;
		item.setStatus('0%');

		var task:DownloadTask = Database.downloadSong(provider, item.songId, Paths.song(item.songId), progress -> {
			item.setStatus(Math.round(progress.totalProgress * 100) + '%');
		}, () -> {
			tasks.remove(item.songId);

			item.markDownloaded();
			tipText.text = 'Downloaded ${item.songId}.';
		}, error -> {
			tasks.remove(item.songId);

			item.downloading = false;
			item.setStatus('Download');
			tipText.text = 'Download failed: $error';
		});

		if (item.downloading)
			tasks.set(item.songId, task);
	}

	override function destroy() {
		for (task in tasks)
			task.cancel();

		super.destroy();
	}
}

class BrowseItem extends FlxSpriteGroup {
	static inline var WIDTH:Int = 540;
	static inline var CONTROLS_WIDTH:Int = 90;

	public var songId:String;
	public var installed:Bool;
	public var downloading:Bool = false;

	var bg:FlxSprite;
	var ui:UIWrapper;

	var nameText:FlxText;
	var infoText:FlxText;
	var button:FlxUIButton;

	var fade:Float = 1;

	public function new(songId:String, chart:Chart, installed:Bool, onPress:BrowseItem->Void) {
		super();

		this.songId = songId;
		this.installed = installed;

		var artist:String = chart.metadata?.artist ?? 'Unknown artist';

		nameText = new FlxText(0, 0, WIDTH - CONTROLS_WIDTH, chart.displayName, 14);
		infoText = new FlxText(0, 0, WIDTH - CONTROLS_WIDTH, '$artist - ${chart.bpm} BPM - ${chart.notes.length} notes', 10);
		infoText.color = FlxColor.GRAY;

		button = UIUtils.makeButton(70, 'Download', () -> onPress(this));

		ui = new UIWrapper();
		ui.column(8, 10, () -> {
			ui.row(0, 0, {vAlign: CENTER}, () -> {
				ui.column(2, () -> {
					ui.item(nameText);
					ui.item(infoText);
				});
				ui.item(button);
			});
		});

		bg = new FlxSprite().makeGraphic(Std.int(ui.width), Std.int(ui.height));
		bg.alpha = 0.08;

		add(bg);
		add(ui);

		if (installed)
			markDownloaded();
	}

	override function update(elapsed:Float) {
		super.update(elapsed);
		bg.alpha = (FlxG.mouse.overlaps(this) ? 0.16 : 0.08) * fade;
	}

	public function setFade(value:Float) {
		fade = value;

		nameText.alpha = fade;
		infoText.alpha = fade;
		button.alpha = (installed ? 0.5 : 1) * fade;
		bg.alpha = 0.08 * fade;
	}

	public function setStatus(text:String) {
		button.label.text = text;
	}

	public function markDownloaded() {
		installed = true;
		downloading = false;
		setStatus('Downloaded');
		setFade(fade);
	}
}
