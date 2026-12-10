"use strict";

// Шкала Безумия над героями. Данные: bex_state["madness_<entindex>"] = {v, st, cl}.
// v 0..100; st: 1 срыв, 2 оцепенение; cl: 1 прояснение.

var bars = {};
// Корневой панели layout нельзя давать id (ошибка компиляции), берём её как контекстную.
var root = $.GetContextPanel();

function GetBar(idx) {
	if (bars[idx]) return bars[idx];
	var bar = $.CreatePanel("Panel", root, "");
	bar.AddClass("BexMadBar");
	var fill = $.CreatePanel("Panel", bar, "");
	fill.AddClass("BexMadFill");
	bar._fill = fill;
	bars[idx] = bar;
	return bar;
}

function Update() {
	var heroes = Entities.GetAllHeroEntities();
	var seen = {};
	var scale = root.actualuiscale_x || 1;

	for (var i = 0; i < heroes.length; i++) {
		var idx = heroes[i];
		var data = CustomNetTables.GetTableValue("bex_state", "madness_" + idx);
		if (!data || (data.v <= 0 && !data.st && !data.cl)) continue;
		if (!Entities.IsAlive(idx)) continue;

		var origin = Entities.GetAbsOrigin(idx);
		if (!origin) continue;
		var offset = Entities.GetHealthBarOffset ? Entities.GetHealthBarOffset(idx) : 200;
		if (offset < 0) offset = 200;
		// [проверить] WorldToScreen возвращает физические пиксели, делим на масштаб интерфейса
		var sx = Game.WorldToScreenX(origin[0], origin[1], origin[2] + offset);
		var sy = Game.WorldToScreenY(origin[0], origin[1], origin[2] + offset);
		if (sx < 0 || sy < 0) continue;

		var bar = GetBar(idx);
		seen[idx] = true;
		bar.style.position = ((sx / scale) - 45) + "px " + ((sy / scale) - 30) + "px 0px";
		bar._fill.style.width = Math.min(100, data.v) + "%";
		bar.SetHasClass("Show", true);
		bar.SetHasClass("Hot", data.v >= 50);
		bar.SetHasClass("Berserk", data.st === 1);
		bar.SetHasClass("Clarity", data.cl === 1 && data.v <= 0);
	}

	for (var key in bars) {
		if (!seen[key]) bars[key].SetHasClass("Show", false);
	}
	$.Schedule(0.03, Update);
}

Update();
