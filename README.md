# 禍言受付所（まがごとうけつけじょ）

どんな呪いでも承ります。
誰にも言えぬ怨念、憎悪、悲哀を匿名で預ける、夜の受付所です。

- 公開予定URL: https://blueskyasteroid-cmd.github.io/magagoto-uketsukejo/
- 構成: GitHub Pages（静的サイト）＋ Supabase（無料枠：投稿の保存・管理者認証）

## 機能

- 禍言投函箱：訪問者はログイン不要・匿名で投稿。内容は管理者だけが閲覧可能
- 参拝者の残響：誰でも閲覧できる公開コメント欄。投稿は管理者の承認後に公開
- 返答：管理者は禍言・残響の全てに返答できる。禍言への返答は「受付所からの返答」に掲示され（元の禍言は公開されない）、残響への返答はそのコメントの下に表示される
- 管理者入口（admin.html）：メール＋パスワードでログインし、受信箱の閲覧・既読管理・削除、コメントの承認・削除、返答の送信・削除ができる
- SEO：タイトル／説明文、sitemap.xml（lastmod付き）、robots.txt、OG／Twitterタグ、正規URL（canonical）、構造化データ（WebSite＋FAQPage）、よくある問いの章、スマホ対応。Google Search Consoleへの登録は未実施（任意）

## 本番接続の手順（Supabase）

1. Supabase でプロジェクト `magagoto` を作る（Regionは東京）
2. SQL Editor で `supabase-setup.sql` の全文を実行する
   - ChatGPT案のSQLを実行済みの場合も、この完成版をもう一度実行すれば管理者用の許可が補われます（何度実行しても大丈夫な作りです）
3. Authentication > Users で管理者ユーザーを1人作成する（メール＋パスワード）
4. Authentication の設定で新規登録（Sign ups）を無効にする
5. Settings > API にある Project URL と anon public key を `config.js` に入れる
   - service_role key は絶対に入れないでください
6. このフォルダの中身を GitHub リポジトリ `magagoto-uketsukejo` の main に上げ、Pages を main / root で有効にする
7. 公開後、Google Search Console にURLを登録し、sitemap.xml を送信する（検索掲載はGoogleの判断のため即時ではありません）

## 試用状態について

`config.js` が空の間は「試用状態」で動き、投稿はその端末のブラウザ内にだけ保存されます。他の人からの投稿は届きません。本番運用には上の Supabase 接続が必要です。

## 運用メモ

投稿は全て受理されます。管理者は受信箱で内容を確認し、返答・既読管理・削除ができます。
