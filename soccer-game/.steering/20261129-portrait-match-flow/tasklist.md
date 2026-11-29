# タスクリスト

## フェーズ1: テスト

- [x] S-04・S-05・S-06 の縦の配置のテスト（Red を確認）
- [x] S-07 の縦の配置のテスト（Red を確認）

## フェーズ2: 実装

- [x] `MatchScreenLayout.apply_orientation`（`Columns` を `BoxContainer` に）と、S-04・S-05・S-06 の `_apply_orientation`
- [x] S-07: タブの段・本体の余白・エリア別・得失点
- [x] S-07: タブの段に左右の余白（ブラウザ版で、タブが画面の端に付いていたのを見て足した。テストは実装の後に足したので Red は無い）

## フェーズ3: 確認

- [x] `soccer-game/tools/run-tests.sh`（86スイート・1234件成功）
- [x] ブラウザ版を縦（390×844）で開き、試合を最後まで進めて、方式の選び直し・ハーフタイム・結果・振り返り（エリア別）を見た（エラーなし）

## フェーズ4: ドキュメント

- [x] 画面設計（縦の配置を持つ画面）・`screen-common.md` §1.2・画面詳細（S-04〜S-07）
- [x] ワイヤーフレーム（S-04〜S-07 に縦の枠）
- [x] コミット前レビュー（`review-pre-commit`）→ `review-report.md`（Critical / High なし。Low 4件を修正）
- [x] 振り返り（`retrospective.md`）
