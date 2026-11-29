## 単純化カタログの一覧（screen-common.md §5 の SimplificationList。FR-23）。チュートリアルの最後の段階と、ゲームの表現範囲（S-10）で
## 共用する。1件を1枚のカード（名前・ゲームでの扱い・実戦では）にし、2列（縦の画面では1列）に並べる。値は LibraryService.simplifications()。
class_name SimplificationList
extends GridContainer

const IN_GAME_PREFIX: String = "ゲームでは: "
const IN_REAL_PREFIX: String = "実戦では: "
const COLUMNS: int = 2


func _init() -> void:
	name = "SimplificationList"
	columns = COLUMNS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("h_separation", 16)
	add_theme_constant_override("v_separation", 16)


## カードの見出し「SIM-01 縦方向のライン調整」。
static func title_of(simplification: SimplificationDef) -> String:
	return "%s %s" % [simplification.id, simplification.name]


## 縦の画面（幅 720px）では1列にする（2列ではカードの文が細切れになる。2026-11-29）。
func set_portrait(portrait: bool) -> void:
	columns = 1 if portrait else COLUMNS


func show_items(simplifications: Array[SimplificationDef]) -> void:
	MatchScreenLayout.clear(self)
	for simplification: SimplificationDef in simplifications:
		add_child(_card(simplification))


## カードごとの文（名前・ゲームでは・実戦では）。テストと画面の確認用。
func card_texts() -> Array[Array]:
	var texts: Array[Array] = []
	for card: Node in get_children():
		if card.is_queued_for_deletion():
			continue
		var lines: Array[String] = []
		for label: Node in card.find_children("*", "Label", true, false):
			lines.append((label as Label).text)
		texts.append(lines)
	return texts


func _card(simplification: SimplificationDef) -> Control:
	var card := PanelContainer.new()
	card.name = simplification.id
	card.theme_type_variation = &"SurfaceCard"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 8)
	card.add_child(lines)
	# 見出しは「SIM-01 縦方向のライン調整」、「実戦では」は caution の色（screen-10-scope.md「ノード構成」・screen-common.md の色）
	MatchScreenLayout.text(lines, "Name", &"CardTitleLabel").text = title_of(simplification)
	MatchScreenLayout.text(lines, "InGame", &"").text = IN_GAME_PREFIX + simplification.in_game
	MatchScreenLayout.text(lines, "InReal", &"CautionLabel").text = IN_REAL_PREFIX + simplification.in_real
	return card
