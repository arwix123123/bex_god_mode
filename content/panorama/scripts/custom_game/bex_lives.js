"use strict";

// Панель жизней Бекс сверху экрана: по «глазу» на каждую жизнь.

function RenderLives(data) {
	if (!data) return;
	var container = $("#BexEyes");
	container.RemoveAndDeleteChildren();
	var max = data.max || 3;
	var lives = data.lives || 0;
	for (var i = 0; i < max; i++) {
		var eye = $.CreatePanel("Panel", container, "");
		eye.AddClass("BexEye");
		if (i >= lives) eye.AddClass("Lost");
	}
	$.GetContextPanel().SetHasClass("LastLife", lives === 1);
}

(function () {
	RenderLives(CustomNetTables.GetTableValue("bex_state", "lives"));
	CustomNetTables.SubscribeNetTableListener("bex_state", function (table, key, data) {
		if (key === "lives") RenderLives(data);
	});
})();
