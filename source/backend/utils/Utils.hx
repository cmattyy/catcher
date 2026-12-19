package backend.utils;

import flixel.FlxG;
import flixel.input.keyboard.FlxKey;
import lime.system.System;
import openfl.Lib;

class Utils {
	static var _oldMuteKeys:Array<FlxKey> = [];
	static var _oldVolumeUpKeys:Array<FlxKey> = [];
	static var _oldVolumeDownKeys:Array<FlxKey> = [];

	public static function mouseLock(active:Bool) {
		FlxG.mouse.visible = !active;
		Lib.application.window.mouseLock = active;
	}

	public static function setVolumeControl(active:Bool) {
		if (active) {
			FlxG.sound.muteKeys = _oldMuteKeys;
			FlxG.sound.volumeUpKeys = _oldVolumeUpKeys;
			FlxG.sound.volumeDownKeys = _oldVolumeDownKeys;
		} else {
			_oldMuteKeys = FlxG.sound.muteKeys;
			_oldVolumeUpKeys = FlxG.sound.volumeUpKeys;
			_oldVolumeDownKeys = FlxG.sound.volumeDownKeys;
			FlxG.sound.muteKeys = null;
			FlxG.sound.volumeUpKeys = null;
			FlxG.sound.volumeDownKeys = null;
		}
	}

	public static function getPlatform():String {
		#if hl
		return "hashlink";
		#elseif android
		return "android";
		#elseif windows
		return "windows (cpp)";
		#elseif linux
		return "linux (cpp)";
		#else
		return "unknown";
		#end
	}

	public static function getSystemName():String {
		return System.platformLabel;
	}
	public static function formatTime(ms:Float):String {
		var time:Int = Std.int(ms / 1000);
		var seconds = time % 60;
		var minutes = Std.int(time / 60) % 60;
		var hours = Std.int(time / 3600);

		if (hours > 0)
			return '$hours:${StringTools.lpad('$minutes', '0', 2)}:${StringTools.lpad('$seconds', '0', 2)}';

		return '$minutes:${StringTools.lpad('$seconds', '0', 2)}';
	}
}
