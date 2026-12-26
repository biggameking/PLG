# First contribution, same rules in both raid modes. No save or inventory writes
# outside this in-memory island. Optional windowed captures stay in .git/.
extends SceneTree

var failures := 0

func check(label: String, passed: bool) -> void:
	print(("PASS " if passed else "FAIL ") + label)
	if not passed:
		failures += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main := load("res://scenes/main.tscn").instantiate() as Node
	root.add_child(main)
	await process_frame
	var g: Game = main.get_node("Game")
	g.state = "play"
	TranslationServer.set_locale("en")
	var start := Vector2i(g.player.pos)
	# Independent of terrain generation: this fixture tests jobs, not placement.
	if not g.place_free("kinbox", start.x - 3, start.y) or not g.place_free("logging_site", start.x + 2, start.y):
		check("fixture has room", false)
		quit(1)
		return
	var site: Dictionary = g.structures[start + Vector2i(2, 0)]
	var worker := g.gen_pal("dozantler", 3, g.player.pos)
	g.deploy_to_base(worker)
	check("deployment alone has no receipt", worker.last_output == "")
	g.tick_assign(2.0)
	check("logger finds the site", worker in site["workers"])
	worker.hunger = 90
	g.tick_production(61.0)
	check("hungry worker yields no wood", worker.last_output == "" and site["store"].is_empty())
	worker.hunger = 0
	for raids in [false, true]:
		g.settings["raids"] = raids
		var before := int(site["store"].get("wood", 0))
		var seconds := 0
		while int(site["store"].get("wood", 0)) == before and seconds < 120:
			g.tick_production(1.0)
			seconds += 1
		var delta := int(site["store"].get("wood", 0)) - before
		check("batch matches deposit raids=%s elapsed=%ds" % [raids, seconds],
			delta == 2 and worker.last_output == "wood" and worker.last_quantity == delta
			and worker.last_destination == "logging_site")
	check("one first-delivery message", g.messages.filter(func(line): return "helped stock" in line).size() == 1)
	g.panel = "kinbox"
	g.mission_idx = 3
	g.catch_counts[worker.species_id] = 3
	for lang in ["en", "zh"]:
		TranslationServer.set_locale(lang)
		for mission in g.MISSIONS:
			var lines: Array = g.hud._wrap_font(tr("★ %s") % tr(mission["text"]), 198.0, 12, 3)
			check("%s mission fits %s" % [lang, mission["text"]], not str(lines.back()).ends_with("…"))
		var report: String = g.hud.work_report(worker)
		print("receipt ", report, " px=", g.hud.font.get_string_size(report, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
		check("localized receipt " + lang, ("木材" if lang == "zh" else "Wood") in report)
		check("receipt fits " + lang, g.hud._clip_px(report, 258, 11) == report)
		if DisplayServer.get_name() != "headless":
			await create_timer(0.35).timeout
			await RenderingServer.frame_post_draw
			check("frame " + lang, root.get_texture().get_image().save_png("res://.git/crew-" + lang + ".png") == OK)
	print("==== CREW: %d failures ====" % failures)
	quit(failures)
