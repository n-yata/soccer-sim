## 画面の上に重ねる部品（ModalOverlay）の枠の幅のテスト（screen-common.md §1.2。2026-11-29）。枠は親（画面）の幅に合わせて、
## 縦（幅 720px）では左右に 16px を空けて縮め、横（幅 1280px）では 720px のまま。
extends GdUnitTestSuite


func _host(size: Vector2) -> Control:
	var host: Control = auto_free(Control.new()) as Control
	add_child(host)
	host.size = size
	return host


func _panel_rect(overlay: ModalOverlay) -> Rect2:
	return (overlay.find_child("Panel", true, false) as Control).get_global_rect()


func _assert_inside_portrait_width(rect: Rect2, message: String) -> void:
	assert_float(rect.position.x).override_failure_message(message).is_greater_equal(16.0)
	assert_float(rect.end.x).override_failure_message(message).is_less_equal(720.0 - 16.0)


func test_the_dialog_fits_a_portrait_screen() -> void:
	var dialog := ConfirmDialog.new()
	_host(Vector2(720, 1280)).add_child(dialog)
	dialog.ask("試合を中断しますか？", "中断する", "続ける")
	await await_idle_frame()
	_assert_inside_portrait_width(_panel_rect(dialog), "Panel")
	for name: String in ["OkButton", "CancelButton"]:
		_assert_inside_portrait_width((dialog.find_child(name, true, false) as Control).get_global_rect(), name)


## 横では 720px のまま。開いたまま縦に回したら、縦の幅に縮める
func test_the_dialog_keeps_its_width_on_landscape_and_shrinks_when_turned() -> void:
	var host: Control = _host(Vector2(1280, 720))
	var dialog := ConfirmDialog.new()
	host.add_child(dialog)
	dialog.ask("試合を中断しますか？", "中断する", "続ける")
	await await_idle_frame()
	assert_float(_panel_rect(dialog).size.x).is_equal(ModalOverlay.PANEL_WIDTH)
	host.size = Vector2(720, 1280)
	await await_idle_frame()
	_assert_inside_portrait_width(_panel_rect(dialog), "Panel")


## 閉じている間に縦に回してから開いても、縦の幅に収める
func test_a_dialog_opened_after_turning_fits_the_portrait_screen() -> void:
	var host: Control = _host(Vector2(1280, 720))
	var dialog := ConfirmDialog.new()
	host.add_child(dialog)
	await await_idle_frame()
	host.size = Vector2(720, 1280)
	await await_idle_frame()
	dialog.ask("試合を中断しますか？", "中断する", "続ける")
	await await_idle_frame()
	_assert_inside_portrait_width(_panel_rect(dialog), "Panel")


## 重ねて開く設定は、中の設定（横では幅 720px）も枠の中に縮め、「ライセンス」と「閉じる」が枠に収まる
func test_the_settings_overlay_fits_its_panel_inside_a_portrait_screen() -> void:
	var overlay := SettingsOverlay.new()
	_host(Vector2(720, 1280)).add_child(overlay)
	overlay.open(UserSettings.new())
	await await_idle_frame()
	var panel_rect: Rect2 = _panel_rect(overlay)
	_assert_inside_portrait_width(panel_rect, "Panel")
	for control: Control in [overlay.panel(), overlay.panel().license_button(), overlay.close_button()]:
		assert_bool(panel_rect.encloses(control.get_global_rect())).override_failure_message(control.name).is_true()


## 試合中のメニューも、縦の画面では枠とボタンが左右 16px の内側に収まる
func test_the_match_menu_fits_a_portrait_screen() -> void:
	var menu := MatchMenu.new()
	_host(Vector2(720, 1280)).add_child(menu)
	menu.open(false)
	await await_idle_frame()
	_assert_inside_portrait_width(_panel_rect(menu), "Panel")
	for button: Button in [menu.settings_button(), menu.suspend_button(), menu.close_button()]:
		_assert_inside_portrait_width(button.get_global_rect(), button.name)
