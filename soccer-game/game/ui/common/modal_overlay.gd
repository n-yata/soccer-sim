## 画面の上に重ねる部品（確認ダイアログ・試合中のメニュー）の土台。画面全体を暗い幕で覆って下の画面の入力を止め、
## 中央の枠（テーマの型 DialogPanel）に中身を並べる。幕の外側を押しても閉じない（screen-03-match.md「画面の状態」）。
## 画面の最後の子として置く（ほかの部品より上に描かれる）。
class_name ModalOverlay
extends Control

const PANEL_WIDTH: float = 720.0
## ボタンの高さ（screen-common.md §1.1 の押せる大きさ 96px 以上）
const BUTTON_HEIGHT: float = 96.0
## 縦の画面（幅 720px）で枠の左右に空ける余白（screen-common.md §1.2。縦の画面の外周と同じ）
const EDGE_MARGIN: float = 16.0

## 中身を並べる場所（継承したクラスが組み立てる）
var body: VBoxContainer
var _dim: ColorRect
var _panel_box: PanelContainer


func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.theme_type_variation = &"DialogPanel"
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	center.add_child(panel)
	_panel_box = panel
	body = VBoxContainer.new()
	body.name = "Body"
	body.add_theme_constant_override("separation", 24)
	panel.add_child(body)


func _ready() -> void:
	_dim.color = get_theme_color(&"dim", &"DialogPanel")
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_width()


## 枠の幅を親（画面）の幅に合わせる（2026-11-29）。横（幅 1280px 以上）では PANEL_WIDTH のまま、縦（幅 720px）では左右に
## EDGE_MARGIN を空けて縮める。重ねる部品は AppScreen ではなく画面の向きを受け取らないので、向きではなく親の幅から決める。
## 閉じている間に親の大きさが変わっても取りこぼさないよう、開くときにも当て直す。
func _fit_width() -> void:
	if not is_inside_tree():
		return
	# 親の大きさが決まる前（幅 0）に呼ばれても、最小の幅を負にしない
	var room: float = maxf(get_parent_area_size().x - EDGE_MARGIN * 2.0, 0.0)
	_panel_box.custom_minimum_size = Vector2(minf(PANEL_WIDTH, room), 0)
	_fit_content(room - _panel_box.get_theme_stylebox(&"panel").get_minimum_size().x)


## 枠の中で中身に使える幅（画面に収まる上限）が決まった。中身が自分の幅を持つ部品（重ねて開く設定）が上書きする。
func _fit_content(_max_width: float) -> void:
	pass


func is_open() -> bool:
	return visible


## 幕と枠を出す（いちばん上に描かれるよう、親の最後の子へ移す）。
## 幕はマウスとタッチしか止めないので、キー操作（矢印・Tab・決定）でも下の画面を押せないよう、フォーカスを中の最初の
## ボタンへ移し、外へ出たら戻す（screen-03-match.md「下の画面の入力を止める」。2026-10-29）。
func _show_overlay() -> void:
	if get_parent() != null:
		get_parent().move_child(self, -1)
	_fit_width()
	visible = true
	focus_first()


## 中の押せる最初のボタンにフォーカスを移す（無ければ何もしない）。
func focus_first() -> void:
	if not is_inside_tree():
		return
	for node: Node in find_children("*", "Button", true, false):
		var button: Button = node as Button
		if button.is_visible_in_tree() and not button.disabled:
			button.grab_focus()
			return


## 重ねた部品の上にさらに重ねたとき（メニューの上の設定など）は、上の部品の中へ移ったフォーカスを取り返さない
## （取り返すと、上の部品を操作できない）。
func _on_focus_changed(control: Control) -> void:
	if visible and control != null and not is_ancestor_of(control) and not _is_in_other_open_overlay(control):
		focus_first()


func _is_in_other_open_overlay(control: Control) -> bool:
	var node: Node = control.get_parent()
	while node != null:
		if node is ModalOverlay and node != self and (node as ModalOverlay).is_open():
			return true
		node = node.get_parent()
	return false


func _hide_overlay() -> void:
	visible = false


static func make_button(node_name: String, label: String, variation: StringName = &"") -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = label
	button.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.theme_type_variation = variation
	return button
