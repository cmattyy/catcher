package objects.ui;

import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;

enum LayoutDirection {
	ROW;
	COLUMN;
}

enum HAlign {
	LEFT;
	CENTER;
	RIGHT;
}

enum VAlign {
	TOP;
	CENTER;
	BOTTOM;
}

class UILayout extends FlxSpriteGroup {
	public var spacing:Float = 4;
	public var padding:Float = 0;
	public var hAlign:HAlign = LEFT;
	public var vAlign:VAlign = TOP;

	public function new(x:Float = 0, y:Float = 0, spacing:Float = 4) {
		super(x, y);
		this.spacing = spacing;
	}

	function get_layoutDirection():LayoutDirection {
		return COLUMN;
	}

	override public function add(object:FlxSprite):FlxSprite {
		super.add(object);
		refresh();
		return object;
	}

	public function refresh():Void {
		for (object in members)
			if (object != null && Std.isOfType(object, UILayout))
				(cast object : UILayout).refresh();

		var contentWidth:Float = width - padding * 2;
		var contentHeight:Float = height - padding * 2;
		var offset:Float = padding;

		for (object in members) {
			if (object == null)
				continue;

			switch (get_layoutDirection()) {
				case ROW:
					object.setPosition(x + offset, y + padding + alignY(contentHeight - getHeight(object)));
					offset += getWidth(object) + spacing;
				case COLUMN:
					object.setPosition(x + padding + alignX(contentWidth - getWidth(object)), y + offset);
					offset += getHeight(object) + spacing;
			}
		}
	}

	function alignX(space:Float):Float {
		return switch (hAlign) {
			case LEFT: 0;
			case CENTER: space / 2;
			case RIGHT: space;
		}
	}

	function alignY(space:Float):Float {
		return switch (vAlign) {
			case TOP: 0;
			case CENTER: space / 2;
			case BOTTOM: space;
		}
	}

	function getWidth(object:FlxSprite):Float {
		return object.width;
	}

	function getHeight(object:FlxObject):Float {
		return object.height;
	}

	override function get_width():Float {
		return measure(getWidth, get_layoutDirection() == ROW);
	}

	override function get_height():Float {
		return measure(getHeight, get_layoutDirection() == COLUMN);
	}

	function measure(size:FlxSprite->Float, stacked:Bool):Float {
		var result:Float = 0;
		var count:Int = 0;

		for (object in members) {
			if (object == null)
				continue;

			result = stacked ? result + size(object) : Math.max(result, size(object));
			count++;
		}

		if (stacked && count > 1)
			result += spacing * (count - 1);

		return result + padding * 2;
	}
}