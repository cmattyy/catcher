package objects.ui;

import objects.ui.UILayout.LayoutDirection;

class UIColumn extends UILayout {
	override function get_layoutDirection():LayoutDirection {
		return COLUMN;
	}
}