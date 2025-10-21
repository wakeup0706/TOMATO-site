package SortEntries::L10N::ja;

use strict;
use warnings;
use base qw(SortEntries::L10N::en_us);
use vars qw( %Lexicon );

%Lexicon = (
# SortEntries.pl
    'Simple sort of entries' => 'エントリーを簡単にグループ分けする',
# SortEntries.pl メニュー向け
    'Sort Entries' => 'ブログ記事グループ',
    'sortentries' => 'ブログ記事グループ',
    'GroupTitle' => 'グループ名',
    'Manage' => '一覧',
    'Create' => '新規',
# config.tmpl
    'active' => '有効にする',
# edit_sortentries.tmpl
    'JSON URL' => 'JSONのURL',
    'Create Sort Entries' => 'ブログ記事のグループを作成',
    'Edit Sort Entries' => 'ブログ記事のグループを編集',
    'Saved your changes.' => '変更を保存しました',
    'Sort box' => 'グループ',
    'Entry box' => 'ブログ記事一覧',
    'Json box' => 'ブログ記事一覧',
# list_sortentries.tmpl
    'Sort Entries List' => 'ブログ記事のグループ一覧',

);

1;

