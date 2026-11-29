# コミット前レビューレポート

## 第1回（2026-11-29）
- 対象: feature/portrait-remaining の main に対する未コミットの差分（*.import を除く）。コード（ui/common の4本・S-08〜S-12）・テスト（5本＋modal_overlay_test.gd）・docs/specs の8本・.steering
- 結果: Critical 0件 / High 0件 / Medium 0件 / Low 4件

## コミット前レビュー結果

対象: worktree portrait-3（feature/portrait-remaining）の main に対する未コミット差分（*.import 除外）。
- コード: `game/ui/common/{modal_overlay,settings_overlay,settings_panel,simplification_list}.gd`、`game/ui/screens/s08〜s12/*.gd`
- テスト: 変更5本＋新規 `game/tests/ui/modal_overlay_test.gd`
- ドキュメント: docs/specs 配下8ファイル、`.steering/20261129-portrait-remaining/`

**Critical / High: 指摘なし。**

### Critical（即時対応必須）
なし

### High（優先対応）
なし

### Medium（対応推奨）
なし

### Low / 改善提案
- [バグ] **S-12 の幅を固定値で決めている**: `settings_screen.gd` の `_apply_orientation` は `MainShell.PORTRAIT_SIZE.x - 32` という固定値を使い、ModalOverlay は親の実幅（`get_parent_area_size()`）を使う。いまは縦の幅が 720 固定なので一致するが、縦の基準の定義が変わったり、より狭い枠に置かれたりすると、S-12 だけが静かにはみ出す。案: `size.x - PORTRAIT_SIDE_MARGIN * 2` にするか、NOTIFICATION_RESIZED で当て直す。今の実害はない。
- [バグ] **親の幅が 32px 未満のとき、最小幅が負になる**: `ModalOverlay._fit_width` の `room` が負になりうる（親の幅が 0 の状態で RESIZED が来たときなど）。負の値が `custom_minimum_size` と `_fit_content` に渡る。Godot では最小幅として効かなくなるだけで、実害はまずない。意図を明確にするなら `maxf(room, 0.0)`。
- [バグ/保守] **ヘッダー内部のノード名に依存している**: `tutorial_screen.gd` は横に戻すとき `_header.get_node("Row")` で ScreenHeader の中のノード名を直接引く。ScreenHeader 側で名前を変えると実行時エラーになる。ScreenHeader に「右側の部品を差し替えるメソッド」を足すほうが安全。なお、戻し先が Spacer の後で、元の並び順と一致することは確認した。
- [運用/テスト] **縦の幅に収まることのテストが2部品だけ**: screen-common.md には「重ねる部品はすべて縦の幅に収める」と書いたが、テストは ConfirmDialog と SettingsOverlay だけ。MatchMenu・LicenseView・NotesPopup・MoveDetailView は、幅を固定した部品が無く、文字列は `MatchScreenLayout.text` で作られ折り返す前提なので、収まるはず。ただし確かめていない。文書の記述を固定するなら、少なくとも MatchMenu で同じテストを1本足すとよい。

### 問題なし
- セキュリティ①: 差分と新規ファイル（steering 文書・テスト）に URL・キー・トークン・ARN は無い（新規ファイルは grep で確認）。②③④: オフラインの UI 配置だけで、外部通信・永続化・入力の解釈・ログ出力を含まないため該当なし。
- バグ: 縦横で変える値（size_flags・clip_text・text_overrun_behavior・custom_minimum_size・余白）が、横に戻すと元の初期値（FILL / false / NO_TRIMMING / SIDE_WIDTH / 24）に戻る。`AppScreen.set_portrait` は同じ向きでは早期 return するので二重に適用されない。`_fit_width` は `is_inside_tree()` で守られ、`_panel_box` は `_init` で必ず代入される。ModalOverlay は PRESET_FULL_RECT なので、親の大きさが変わると RESIZED が届く。閉じている間に向きが変わっても `_show_overlay` で当て直す。横の幅は `minf(PANEL_WIDTH, room)` で上限 720 を保つ。テストは実際の配置矩形・列数・親子関係を検証していて、恒真のアサーションや空振りは見当たらない。縦から横へ戻すケースも含む。
- 性能: 追加した処理は RESIZED のたびに幅を1回計算するだけ。ループ内の I/O も、件数に比例して伸びる処理も無い。
- 運用: 配置だけの変更で、保存形式・設定キーの互換性に影響しない。revert で戻せる。画面設計・詳細設計・共通設計の文書は実装と一致している（HeaderSecondRow 72px・688px・1列化など）。

### 未検証
- テストは実行していない（依頼元の報告「1244件成功」を前提にした）。
- MatchMenu・LicenseView・NotesPopup・MoveDetailView を縦の幅で開いたときの実際の表示。
- `wireframes.drawio` の描画内容（URL が無いことだけ確認）。
- `.steering` 配下の3文書は、機密語の grep だけで内容は読んでいない。

### 総合評価
Critical / High は無いので、コミットしてよい。Low 4件は申し送りでよいが、S-12 の固定値と重ねる部品のテスト不足は、次の作業で直すことを勧める。

### 対応
- S-12 の幅を固定値で決めている → **直さない**。`_apply_orientation` は MainShell が基準解像度を切り替える前に呼ばれ、その時点の `size` は前の向きの大きさなので、`size.x` から決めると縦への切り替えで誤った幅になる。縦の幅は基準解像度（`MainShell.PORTRAIT_SIZE`）で固定されているので、そこから決める。理由をコメントに書いた
- 親の幅が 32px 未満のとき最小幅が負になる → **修正**。`ModalOverlay._fit_width` で `maxf(..., 0.0)` の下限を付けた
- ヘッダー内部のノード名に依存している → **直さない**。S-07（タブの段）と同じ形にそろえている。名前が変われば、横に戻したときの親子関係を確かめるテスト（`tutorial_screen_test` の縦→横）が落ちるので、黙って壊れることはない
- 縦の幅のテストが2部品だけ → **修正**。試合中のメニューのテストを足した（`test_the_match_menu_fits_a_portrait_screen`。実装の後に足したので Red は無い。ブラウザ版でも縦で開いて確かめた）。LicenseView・NotesPopup・MoveDetailView は、同じ ModalOverlay の枠で幅を固定した中身を持たないので、テストは足していない
- 修正後に `run-tests.sh` を流し、87スイート・1245件すべて成功（170秒。同じ変更で、181秒・190秒で時間切れになった回が2回あった。新しく足したテストは合わせて約1秒で、ui のスイートだけなら71秒で全件成功。元から上限の180秒に近く、機械の速さのばらつきで上限を越えた）

## レビュー完了（2026-11-29）
- 最終ラウンド: 第1回（Critical / High が無いので再レビューは行わない）
- 新たな Critical / High: なし
- 積み残し: S-12 の幅を固定値で決めていることと、ヘッダー内部のノード名への依存（どちらも、上の理由で直さないと判断した）
