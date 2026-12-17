package objects.ui;

import objects.ui.UILayout.LayoutDirection;

class UIRow extends UILayout {
	override function get_layoutDirection():LayoutDirection {
		return ROW;
	}
}