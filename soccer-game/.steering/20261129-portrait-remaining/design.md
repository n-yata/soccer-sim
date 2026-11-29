# 設計

## 方針

1・2回目と同じく、各画面の `_apply_orientation(portrait)` で配置だけを組み替える（状態は変えない）。並べる箱は `BoxContainer`。
縦の左右の余白は 16px（S-03・S-07 と同じ）。

## 画面ごと

| 画面 | 縦の配置 |
|---|---|
| S-08 | 外周の左右 16px。ヘッダーの右の部品（`HeaderRight`）を、ヘッダーの下の段（`HeaderSecondRow`、高さ 72px。S-03 の2段目と同じ）へ移す。盤面は `MatchBoardPanel.set_portrait`。最後の段階（`ScopeView` を `BoxContainer` に）は一覧を上・説明と完了を下（`ScopeSide` の最小の幅を外す）。一覧は1列 |
| S-09 | 本体の左右 16px。`QuestionView` を `BoxContainer` にし、場面の図（`ScenePane`）を上・操作の列（`SideColumn`。最小の幅を外し、余った高さを受ける）を下。学習目標の一覧（`ListView`）は1列。場面の図（650×456）は幅 688px に入る |
| S-10 | 本体の左右 16px。`SimplificationList` を1列 |
| S-11 | 本体の左右 16px。`Columns` を `BoxContainer` にし、通算（`TotalsCard`。最小の幅を外す）を上・一覧（余った高さを受ける）を下 |
| S-12 | `SettingsPanel.fit_width` で幅を 688px（720 − 16 × 2）に縮める |

## 重ねる部品（`ModalOverlay`）

枠は画面の向きを受け取らない（画面の子として置かれ、`AppScreen` ではない）ので、向きではなく親の幅から決める:
枠の最小の幅 ＝ min(720, 親の幅 − 16 × 2)。親の大きさが変わったとき（`NOTIFICATION_RESIZED`）と開くときに当て直す。
横（幅 1280px 以上）では 720px のままで、今と変わらない。設定を重ねる `SettingsOverlay` は、中の `SettingsPanel` も枠の中の幅
（枠の幅 − 枠の内側の余白）に縮める（`_fit_width` を上書き）。
