package objects.ui;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import objects.ui.UILayout.HAlign;
import objects.ui.UILayout.VAlign;

typedef UIStyle = {
	?hAlign:HAlign,
	?vAlign:VAlign
}

class UIWrapper extends FlxSpriteGroup {
	var root:UIColumn;
	var current:UILayout;

	public function new(x:Float = 0, y:Float = 0) {
		super(x, y);

		root = new UIColumn(0, 0, 0);
		current = root;
		add(root);
	}

	public function row(spacing:Float = 4, padding:Float = 0, ?style:UIStyle, build:Void->Void):Void {
		nest(new UIRow(0, 0, spacing), padding, style, build);
	}

	public function column(spacing:Float = 4, padding:Float = 0, ?style:UIStyle, build:Void->Void):Void {
		nest(new UIColumn(0, 0, spacing), padding, style, build);
	}

	public function item<T:FlxSprite>(object:T):T {
		current.add(object);
		refresh();
		return object;
	}

	public function refresh():Void {
		root.refresh();
	}

	function nest(layout:UILayout, padding:Float, style:Null<UIStyle>, build:Void->Void):Void {
		var parent = current;
		layout.padding = padding;
		layout.hAlign = style?.hAlign ?? LEFT;
		layout.vAlign = style?.vAlign ?? TOP;
		parent.add(layout);

		current = layout;
		build();
		current = parent;

		refresh();
	}

	override function get_width():Float {
		return root.width;
	}

	override function get_height():Float {
		return root.height;
	}
}
