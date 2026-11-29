# タスクリスト

## フェーズ1: テスト

- [x] S-08〜S-12 の縦の配置のテスト（Red を確認。gdUnit が失敗の後のテストを飛ばすので、`-i` で外して残りも Red を確認）
- [x] 重ねる部品の枠の幅のテスト（`modal_overlay_test.gd`。Red を確認）

## フェーズ2: 実装

- [x] S-08 チュートリアル（ヘッダーの下の段・盤面・最後の段階）
- [x] S-09 理解度チェック
- [x] S-10 表現範囲・`SimplificationList.set_portrait`
- [x] S-11 戦績
- [x] S-12 設定・`SettingsPanel.fit_width`
- [x] `ModalOverlay` の枠の幅（親の幅から決める）・`SettingsOverlay`

## フェーズ3: 確認

- [x] `soccer-game/tools/run-tests.sh`（87スイート・1245件成功。170秒）
- [x] ブラウザ版を縦（390×844）で開き、理解度チェック（一覧・問題）・表現範囲・戦績（0件）・設定・チュートリアル（説明・手を選ぶ段階・
      判定理由の後）・やめるかの確認・試合中のメニュー・重ねて開く設定を見た（エラーなし）

## フェーズ4: ドキュメント

- [x] `screen-common.md` §1.2・`ModalOverlay` の行・画面設計・画面詳細（S-08〜S-12）
- [x] ワイヤーフレーム（S-08〜S-12 に縦の枠）
- [x] コミット前レビュー（`review-pre-commit`）→ `review-report.md`（Critical / High なし。Low 2件を修正、2件は理由を残して直さない）
- [x] 振り返り（`retrospective.md`）
