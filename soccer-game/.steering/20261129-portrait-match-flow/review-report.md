# コミット前レビューレポート

## 第1回（2026-11-29）
- 対象: feature/portrait-match-flow の `git diff`（GDScript 7本・テスト2本・設計書6本・ワイヤーフレーム）と
  `soccer-game/.steering/20261129-portrait-match-flow/`。`*.import` の改行コードのみの差は対象外
- 結果: Critical 0件 / High 0件 / Medium 0件 / Low 4件

## コミット前レビュー結果

対象: worktree `soccer-sim-worktrees/portrait-2`（feature/portrait-match-flow）の `git diff`。`*.import` は除いた。中身は GDScript 7本（match_screen_layout.gd、S-04/S-05/S-06 の画面スクリプト、review_screen.gd、review_goals_page.gd）、テスト2本（match_screens_test.gd、review_screen_test.gd）、設計書6本とワイヤーフレームの drawio。これに未追跡の `.steering/20261129-portrait-match-flow/`（requirements/design/tasklist）を加えた。

**Critical / High の指摘はない。**

### Critical（即時対応必須）
- なし

### High（優先対応）
- なし

### Medium（対応推奨）
- なし

### Low / 改善提案
- [運用/保守] **`handle_back` の説明コメントが新しい関数に付いてしまっている**: style_change_screen.gd、halftime_screen.gd、result_screen.gd の3本で起きている。`_apply_orientation` を既存の `## 戻る操作: …` と `func handle_back()` の間に差し込んだ。そのため `##` の説明（戻る操作の説明＋縦の説明の2行）が `_apply_orientation` の説明として扱われ、`handle_back` には説明が付かなくなる。動作は変わらないが、ドキュメントコメントが入れ替わる。
- [保守] **使われていない変数 `_layout`**: review_screen.gd の `var _layout: VBoxContainer`（161行目で代入しているだけで、どこからも読まれていない）。消すか、使う予定があるならそれを書いておく。
- [保守] **テストの行に不自然な空白がある**: match_screens_test.gd の新しいテストに、`.override_failure_message(message + " " + control.name) 					.is_true()` と、1行の途中にタブが続く箇所がある。構文としては通るが、整形が崩れたものに見える。1行にまとめるか、`\` で改行する。
- [テスト] **縦→横に戻したときの検査が並び順だけ**: どちらのテストも、横へ戻したあとは左右の並び（`end.x <= position.x`）と、タブがヘッダーの中に戻ったことしか見ていない。`SideColumn` の幅 `SIDE_WIDTH`、凡例の幅、`GoalList` の幅 400、本体の左右余白 24 が戻ったかは固定されていない。実装を読んだ限り、どれも元の値に戻している。戻し漏れが起きても例外は出ず、見た目が静かに崩れるだけなので、最小幅の検査を1行ずつ足しておくと安心。

### 問題なし
- **セキュリティ**
  - ①シークレット・URL・クラウドのアカウント情報は、コード・設計書・steering 文書のどこにも無い（`http(s)://`・key・token・secret・password・arn・12桁の数字で検索した）。
  - ②認証・認可、③インジェクション、④情報漏洩: 差分は画面の配置の組み替えだけで、外部入力・通信・永続化・ログ出力を含まないので該当しない。OWASP に当たるものもない。
- **バグ・正しさ**
  - 呼び出し順: 各画面は `_init` で組み立て、ScreenSwitcher は `add_child` → `set_portrait` → `enter` の順に呼ぶ。`AppScreen.set_portrait` は向きが変わったときだけ `_apply_orientation` を呼ぶ。`find_child` が null を返す経路は無い。
  - 横へ戻したときの値: `size_flags_vertical` は `SIZE_FILL`、最小サイズは `SIDE_WIDTH` と `GOAL_LIST_WIDTH`、余白は `BODY_SIDE_MARGIN`=24 に戻る。どれも組み立て時の値と一致している。
  - タブの付け替え: `add_to_right` はもともと Row の末尾（Spacer の後）に足していた。`reparent(Row, false)` も末尾に足すので、元の位置に戻る。
  - 型の変更: `HBoxContainer` から `BoxContainer` への変更で壊れる呼び出し元は無い。`goals_page()` の戻り値は `ReviewGoalsPage` 型のまま。
  - 凡例のラベルは折り返しなので、縦で最小幅を 0 にしても横にはみ出さない。局面別・時間帯のページには固定幅が無い。
  - テストは実際の配置（グローバルな矩形）を見ており、恒真テストではない。
- **性能**: 向きが変わったときに数個のノードを組み替えるだけ。
- **運用**: 設計書に縦の配置とノードの型の変更が書かれている。差分は配置だけなので revert で戻せる。

### 未検証
- テストの実行と、ブラウザで 390×844 の縦で見る確認は、レビュー役は行っていない（依頼元の確認済みの事実を前提にした）。
- 縦で局面別・時間帯のタブを開いたときの見た目は、テストもブラウザ確認も対象外。
- wireframes.drawio の差分は、機密の文字列が無いかだけ検索した。
- steering 文書3本は機密情報の有無だけを検索した。

### 総合評価
Critical / High の指摘はない。コミットしてよい。Low のうち、`handle_back` の説明コメントのずれ（3本）はコミット前に直すことを勧める。

### 対応
- Low（`handle_back` の説明コメントのずれ）: 3本とも、`_apply_orientation` を説明コメントの前へ移し、`## 戻る操作…` が `handle_back` に付く形に戻した
- Low（使われていない `_layout`）: 消した（タブの段を `TabRow` にしたので、`_layout` を読む所が無くなっていた）
- Low（テストの行の空白）: 1行にまとめた（前の編集で行の継続の `\` が失われていた）
- Low（横へ戻したときの幅）: S-04〜S-06 で操作の列の幅が `SIDE_WIDTH` 以上、S-07 で得点の一覧の幅が `GOAL_LIST_WIDTH` 以上・本体の左の余白が
  `BODY_SIDE_MARGIN` であることを足した（戻し漏れを検出する）
- 修正後、`run-tests.sh` で 86 スイート・1234 件成功
- Medium 以上の指摘が無いため、再レビューは行わない

## レビュー完了（2026-11-29）
- 最終ラウンド: 第1回
- 新たな Critical / High: なし
- 積み残し: なし（Low 4件はすべて修正）
- 未検証のまま残るもの: 縦の局面別・時間帯のタブの見た目（ブラウザ版ではエリア別だけを見た）、Android 実機、ワイヤーフレームの見た目
