// Potion of Fleetfoot (the Goblin Grunt potion) also eases Dynamic Duo's Shuffle (Reforged):
// 1 less Action Point and half the Fatigue. Shuffle's cost still depends on the ground it starts from.
::mod_CER.FleetfootShuffleLine <- {
	id = 13,
	type = "text",
	icon = "ui/icons/special.png",
	text = "Dynamic Duo's Shuffle costs [color=" + ::Const.UI.Color.PositiveValue + "]1[/color] less Action Point and [color=" + ::Const.UI.Color.PositiveValue + "]50%[/color] less Fatigue"
};

// Puts the Shuffle line right after the potion's Fatigue line (or at the end if that line isn't found)
::mod_CER.addFleetfootShuffleLine <- function( _tooltip )
{
	foreach (i, entry in _tooltip)
	{
		if ("text" in entry && entry.text != null && entry.text.find("Fatigue costs of the Rotation") != null)
		{
			_tooltip.insert(i + 1, clone ::mod_CER.FleetfootShuffleLine);
			return _tooltip;
		}
	}
	_tooltip.push(clone ::mod_CER.FleetfootShuffleLine);
	return _tooltip;
};

::mod_CER.HooksMod.hook("scripts/skills/actives/rf_dynamic_duo_shuffle_skill", function(q) {
	q.onAfterUpdate = @(__original) { function onAfterUpdate( _properties )
	{
		__original(_properties);
		// Off the map Shuffle shows only its base cost, so the discount is applied once the man stands on a tile
		if (!_properties.IsFleetfooted || !this.getContainer().getActor().isPlacedOnMap())
			return;
		this.m.ActionPointCost = ::Math.max(0, this.m.ActionPointCost - 1);
		this.m.FatigueCost = ::Math.floor(this.m.FatigueCost * 0.5);
	}}.onAfterUpdate;
});

foreach (file in ["scripts/skills/effects/goblin_grunt_potion_effect", "scripts/items/misc/anatomist/goblin_grunt_potion_item"])
{
	::mod_CER.HooksMod.hook(file, function(q) {
		q.getTooltip = @(__original) { function getTooltip()
		{
			return ::mod_CER.addFleetfootShuffleLine(__original());
		}}.getTooltip;
	});
}
