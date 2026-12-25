# GEAR RUSH Webプレイテスト

[ブラウザで遊ぶ](https://codecashdev.github.io/gear-rush-web-artifact/)

機体を組み替えて峡谷を駆け抜ける、縦画面の3Dランナーシューティングです。WebGL 2.0 対応のブラウザで開いてください。初回はゲームデータの読み込みに時間がかかります。

- 整備庫でステージ名を押すとマップが開きます。今のステージで遊ぶ場合はそのまま「出撃」を押してください。
- 左右にスワイプ、またはマウスでドラッグして移動します。射撃は自動です。
- 装備や進行状況はブラウザに保存されます。サイトデータを消すとセーブも消えます。

## 配布版の更新

このリポジトリにはWeb用の設定、起動画面、公開手順を置いています。ビルドにはゲーム本体のリポジトリ、Godot 4.8 正式版、Bash、Python 3、Gitが必要です。WebエクスポートテンプレートはGodot本体と同じ版を使います。公開にはGitHub CLIを使用します。

1. このリポジトリの隣にゲーム本体を `gear-rush` として配置し、`./build.sh` を実行します。既定では本体の `HEAD` を使用します。別の場所やコミットを指定する場合は `./build.sh ../gear-rush <commit>` の形式で実行します。
2. `build/gear-rush-web.zip` を空のディレクトリに展開し、そのディレクトリで `python3 -m http.server 8000 --bind 127.0.0.1` を実行します。[ローカル版](http://127.0.0.1:8000/)で起動と操作を確認します。
3. 以下の手順で新しいリリースを作り、公開するタグを更新します。同じタグが存在する場合は末尾に `-2` などを付けます。

```bash
tag="web-$(date -u +%Y%m%d)-main-$(cut -c1-7 build/source.txt)"
gh release create "$tag" build/gear-rush-web.zip --target main --title "GEAR RUSH $tag" --notes "Web playtest"
printf '%s\n' "$tag" > playtest-build.txt
git add playtest-build.txt
git commit -m "Publish $tag"
git push origin main
```

[公開ワークフロー](https://github.com/CodeCashDev/gear-rush-web-artifact/actions/workflows/publish.yml)が指定したZIPを展開してGitHub Pagesへ配布します。既存のリリースを再配布する場合は **Run workflow** でブランチ `main` と対象のタグを指定します。[Pages設定](https://github.com/CodeCashDev/gear-rush-web-artifact/settings/pages)の公開元は **GitHub Actions** です。

## ライセンス情報

[Godot Engine](https://codecashdev.github.io/gear-rush-web-artifact/Godot-notices.txt) ・ [Noto Sans JP](https://codecashdev.github.io/gear-rush-web-artifact/NotoSansJP-OFL.txt)
