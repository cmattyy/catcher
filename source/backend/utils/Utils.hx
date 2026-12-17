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
}
