package backend.providers;

import backend.types.Chart;
import flixel.FlxG;
import haxe.Json;
import haxe.io.Path;
import openfl.events.Event;
import openfl.events.IOErrorEvent;
import openfl.events.ProgressEvent;
import openfl.net.URLLoader;
import openfl.net.URLLoaderDataFormat;
import openfl.net.URLRequest;
import sys.FileSystem;
import sys.io.File;

typedef ProviderInfo = {
	id:String,
	name:String,
	description:String,
	version:String
}

typedef DatabaseInfo = {
	apiLevel:Int
}

typedef DatabaseProvider = {
	provider:ProviderInfo,
	database:DatabaseInfo,
	songs:Array<String>
}

typedef TrackedProvider = {
	url:String,
	indexUrl:String,
	data:DatabaseProvider
}

typedef DownloadProgress = {
	file:String,
	fileIndex:Int,
	fileCount:Int,
	bytesLoaded:Float,
	bytesTotal:Float,
	fileProgress:Float,
	totalProgress:Float
}

typedef DownloadTask = {
	cancel:Void->Void
}

class Database {
	public static final API_LEVEL:Int = 1;
	public static final OFFICIAL_PROVIDER_URL:String = 'https://raw.githubusercontent.com/corecathx/catcher-songs/refs/heads/main/index.json';

	public static var activeProviders:Array<TrackedProvider> = [];

	public static function init() {
		activeProviders = [];

		load(OFFICIAL_PROVIDER_URL, (_, _) -> {
			trace('loaded official database');
		}, error -> {
			trace('failed to load official database: ' + error);
		});

		for (url in getSaved())
			load(url, (id, _) -> {
				trace('loaded saved provider: ' + id);
			}, error -> {
				trace('failed to load saved provider ' + url + ': ' + error);
			});
	}

	public static function load(url:String, onSuccess:(String, DatabaseProvider) -> Void, onError:String->Void) {
		var loader:URLLoader = new URLLoader();

		loader.addEventListener(Event.COMPLETE, _ -> {
			var provider:DatabaseProvider;

			try {
				provider = cast Json.parse(cast loader.data);
			} catch (e:Dynamic) {
				onError('Invalid JSON.');
				return;
			}

			if (provider == null || provider.provider == null || provider.database == null || provider.songs == null) {
				onError('Invalid database manifest.');
				return;
			}

			if (provider.provider.id == null || provider.provider.id == '') {
				onError('Missing provider ID.');
				return;
			}

			if (provider.provider.name == null || provider.provider.name == '') {
				onError('Missing provider name.');
				return;
			}

			if (provider.provider.description == null || provider.provider.version == null) {
				onError('Missing provider metadata.');
				return;
			}

			if (provider.database.apiLevel != API_LEVEL) {
				onError('Incompatible API level: ' + provider.database.apiLevel);
				return;
			}

			if (findTracked(provider) != null) {
				onError('Provider already loaded: ' + provider.provider.id);
				return;
			}

			var root:String = url.substr(0, url.lastIndexOf('/') + 1);

			activeProviders.push({
				url: root,
				indexUrl: url,
				data: provider
			});

			onSuccess(provider.provider.id, provider);
		});

		loader.addEventListener(IOErrorEvent.IO_ERROR, event -> {
			onError(event.text);
		});

		loader.load(new URLRequest(url));
	}

	public static function fetchSongs(provider:DatabaseProvider, onSuccess:Array<Chart>->Void, onError:String->Void) {
		var tracked:TrackedProvider = findTracked(provider);

		if (tracked == null) {
			onError('Provider is not loaded.');
			return;
		}

		var songs:Array<Chart> = [];
		var index:Int = 0;

		function next() {
			if (index >= provider.songs.length) {
				onSuccess(songs);
				return;
			}

			var songId:String = provider.songs[index++];
			var url:String = tracked.url + 'list/' + songId + '/chart.json';
			var loader:URLLoader = new URLLoader();

			loader.addEventListener(Event.COMPLETE, _ -> {
				var song:Chart;

				try {
					song = Chart.fromJson(cast loader.data);
				} catch (e:Dynamic) {
					onError('Invalid song JSON: ' + songId);
					return;
				}

				songs.push(song);
				next();
			});

			loader.addEventListener(IOErrorEvent.IO_ERROR, event -> {
				onError('Failed to fetch song ' + songId + ': ' + event.text);
			});

			loader.load(new URLRequest(url));
		}

		next();
	}

	public static function downloadSong(provider:DatabaseProvider, songId:String, destination:String, onProgress:DownloadProgress->Void, onSuccess:Void->Void,
			onError:String->Void):DownloadTask {
		var cancelled:Bool = false;
		var current:URLLoader = null;

		var task:DownloadTask = {
			cancel: () -> {
				cancelled = true;
				if (current != null)
					try
						current.close()
					catch (e:Dynamic) {}
			}
		};

		var tracked:TrackedProvider = findTracked(provider);

		if (tracked == null) {
			onError('Provider is not loaded.');
			return task;
		}

		if (!provider.songs.contains(songId)) {
			onError('Song not found: ' + songId);
			return task;
		}

		var baseUrl:String = tracked.url + 'list/' + songId + '/';
		var manifest:URLLoader = new URLLoader();
		current = manifest;

		manifest.addEventListener(Event.COMPLETE, _ -> {
			if (cancelled)
				return;

			var files:Array<String> = [];

			for (line in (cast manifest.data : String).split('\n')) {
				var file:String = StringTools.trim(line);

				if (file == '' || StringTools.startsWith(file, '#'))
					continue;

				if (file.indexOf('\\') != -1 || StringTools.startsWith(file, '/') || file.split('/').contains('..')) {
					onError('Invalid file path: ' + file);
					return;
				}

				files.push(file);
			}

			var index:Int = 0;

			function report(file:String, loaded:Float, total:Float) {
				if (onProgress == null)
					return;

				var fileProgress:Float = total > 0 ? Math.min(loaded / total, 1) : 0;

				onProgress({
					file: file,
					fileIndex: index,
					fileCount: files.length,
					bytesLoaded: loaded,
					bytesTotal: total,
					fileProgress: fileProgress,
					totalProgress: ((index - 1) + fileProgress) / files.length
				});
			}

			function next() {
				if (cancelled)
					return;

				if (index >= files.length) {
					onSuccess();
					return;
				}

				var file:String = files[index++];
				var filePath:String = destination + '/' + file;
				var directory:String = Path.directory(filePath);

				try {
					if (!FileSystem.exists(directory))
						FileSystem.createDirectory(directory);
				} catch (e:Dynamic) {
					onError('Failed to create directory for ' + file + ': ' + e);
					return;
				}

				var loader:URLLoader = new URLLoader();
				loader.dataFormat = URLLoaderDataFormat.BINARY;
				current = loader;

				loader.addEventListener(ProgressEvent.PROGRESS, event -> {
					if (cancelled)
						return;
					report(file, event.bytesLoaded, event.bytesTotal);
				});

				loader.addEventListener(Event.COMPLETE, _ -> {
					if (cancelled)
						return;

					try {
						File.saveBytes(filePath, cast loader.data);
					} catch (e:Dynamic) {
						onError('Failed to save file ' + file + ': ' + e);
						return;
					}

					report(file, loader.bytesTotal, loader.bytesTotal);
					next();
				});

				loader.addEventListener(IOErrorEvent.IO_ERROR, event -> {
					if (cancelled)
						return;
					onError('Failed to download ' + file + ': ' + event.text);
				});

				loader.load(new URLRequest(baseUrl + file));
			}

			next();
		});

		manifest.addEventListener(IOErrorEvent.IO_ERROR, event -> {
			if (cancelled)
				return;
			onError('Failed to fetch song file list: ' + event.text);
		});

		manifest.load(new URLRequest(baseUrl + '.files'));

		return task;
	}

	static function findTracked(provider:DatabaseProvider):TrackedProvider {
		for (item in activeProviders)
			if (item.data.provider.id == provider.provider.id)
				return item;

		return null;
	}

	public static function isOfficial(tracked:TrackedProvider):Bool {
		return tracked.indexUrl == OFFICIAL_PROVIDER_URL;
	}

	public static function addProvider(url:String, onSuccess:(String, DatabaseProvider) -> Void, onError:String->Void) {
		load(url, (id, provider) -> {
			var saved:Array<String> = getSaved();

			if (url != OFFICIAL_PROVIDER_URL && !saved.contains(url)) {
				saved.push(url);
				setSaved(saved);
			}

			onSuccess(id, provider);
		}, onError);
	}

	public static function removeProvider(tracked:TrackedProvider):Bool {
		if (isOfficial(tracked))
			return false;

		activeProviders.remove(tracked);

		var saved:Array<String> = getSaved();
		saved.remove(tracked.indexUrl);
		setSaved(saved);

		return true;
	}

	static function getSaved():Array<String> {
		var saved:Array<String> = Preferences.data.providers ?? [];
		return saved.copy();
	}

	static function setSaved(urls:Array<String>) {
		Preferences.data.providers = urls;
		FlxG.save.flush();
	}
}
