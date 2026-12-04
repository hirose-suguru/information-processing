<!-- BEGIN DOTFILES REPO INIT -->

# このrepoの運用の注意点
- ユーザーの言う repo直下 はworktreeのrepoの直下ではなく、mainのrepoの直下である。

- repoの運用は以下のようにする。新しいbranchやworktreeを作る場合はmain branchの以下の部分にbranchとworktreeと運用方法を追加し、その変更を全branchに適用する。各branchの用途や場所を全branchで共有するためである。
```
<branch> <worktree>: <用途>
main repo-root: このrepoに関わる全体設定(全体のgit設定やAIの設定), 開発用branch で動作確認が終わっている機能を本実装として載せる。
```

- ユーザーから場所を指定されていないメモは`temporary-notes/`に書く。`YYYY-MM-DD_Thh:mm_<内容>.md`のファイル形式とする。このdirは`.gitignore`に追加しているためcommitしない。

# コーディングの規約
- クラスを起点に考える。辞書を引き回さない。
- stage, state はenumで持つ。
- 1つの関数, moduleは1つの責務のみを持つ。
- 純粋関数と副作用関数は分離する。
- parse, 正規化と値のチェックは分離する。
- comment outは Why not <内容>: <理由> で書く。可読性のためにコメントアウトを2行に改行などしなくていい。
<!-- END DOTFILES REPO INIT -->

