# 設計書

1回目の土台（`MainShell`・`ScreenSwitcher`・`AppScreen.set_portrait`／`_apply_orientation`）をそのまま使い、画面ごとに
`_apply_orientation` を足す。

| 画面 | 縦の配置 |
|---|---|
| S-04・S-05・S-06 | 共通の骨組み `MatchScreenLayout` に `apply_orientation(root, portrait)` を足す。`Columns` を `BoxContainer` にし、縦では本体（`InfoPane`）を上・操作の列（`SideColumn`）を下に積み、操作の列の最小の幅を外して2つで余った高さを分ける。3画面は `_apply_orientation` でこれを呼ぶだけ |
| S-07 | タブを、縦ではヘッダーの下の段（`TabRow`。左右の余白 16px）へ `reparent` し、横ではヘッダーの行の末尾へ戻す。本体の左右の余白を 16px（作戦ボードの最小の幅 680px のため）。`AreaPage` を `BoxContainer` にして上下に積み、`ReviewGoalsPage` を `BoxContainer` の派生にして `set_portrait` で上下に積む（得点の一覧の高さ 320px） |

## テスト戦略

- S-04・S-05・S-06: 3つの段階（方式の選び直し・ハーフタイム・試合終了）で開き、縦で本体が操作の列の上、本体・操作の列・主ボタンが
  720×1280 に収まり、主ボタンが画面の下端。横に戻せば左右
- S-07: 縦でタブがヘッダーの下（左右 16px）、エリア別は作戦ボードが凡例の上で最小の大きさを保つ、得失点は得点の一覧がその前のターンの上。
  横に戻せばタブがヘッダーの中、得点の一覧が左
- ブラウザ版を縦で開いて試合を最後まで進め、方式の選び直し・ハーフタイム・結果・振り返りの画面を見る
