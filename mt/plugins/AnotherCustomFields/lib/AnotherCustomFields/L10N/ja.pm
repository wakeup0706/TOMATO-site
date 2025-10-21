package AnotherCustomFields::L10N::ja;

use strict;
use base 'AnotherCustomFields::L10N::en_us';
use vars qw( %Lexicon );

%Lexicon = (
    # config.yaml
    'Hajime Fujimoto' => '藤本　壱',
    'This plugins adds another custom fields functionality.' => 'もう1つのカスタムフィールド機能を追加します。',

    # system_config.tmpl
    'Install Template' => 'テンプレートのインストール',
    'Install system template for AnotherCustomFields.' => 'AnotherCustomFields用のシステムテンプレートをインストールする',
    'To install template, this plugin requires you to superuser permission.' => 'テンプレートをインストールするには、システム管理者権限が必要です。',

    # install_template.tmpl
    'System template for AnotherCustomFields was installed.' => 'AnotherCustomFields用のシステムテンプレートをインストールしました。',

    # lib/CMS.pm
    'Choose [_1]' => '[_1]を選択',
    'Remove [_1]' => '[_1]を削除',
    'Edit asset error : [_1]' => 'アイテムの編集でエラーが発生しました : [_1]',
    "Field '[_1]' is required to set value." => '「[_1]」フィールドは入力必須です。',
    "Field '[_1]' must be in the format YY-MM-DD HH:MM:SS." => '「[_1]」フィールドの値はYY-MM-DD HH:MM:SSの形式でなければなりません。',
    "Field '[_1]' must be in the format YY-MM-DD." => '「[_1]」フィールドの値はYY-MM-DDの形式でなければなりません。',
    "Field '[_1]' must be in the format HH:MM:SS." => '「[_1]」フィールドの値はHH:MM:SSの形式でなければなりません。',
    "Invalid date '[_1]'; dates should be real dates." => '「[_1]」は不正な日時です。実在の日時を入力してください。',
    "Invalid phone number '[_1]'" => '「[_1]」は不正な電話番号です。',
    "Invalid zip code '[_1]'" => '「[_1]」は不正な郵便番号です。',
    "Invalid field type '[_1]'. Maybe plugin for field type '[_1]' is not installed." => 'フィールドタイプ「[_1]」は不正です。フィールドタイプ「[_1]」用のプラグインがインストールされていないと思われます。',

    # lib/ContextHandler.pm
    'No field for tag [_1]', '[_1]に対応するフィールドがありません。',
    'Not in [_1] context for tag [_2]' => '[_2]のコンテキストではないので、[_1]タグを利用することはできません。',

    # lib/BackupRestore.pm
    'Restoring item field of [_1]' => '[_1]のアイテムのフィールドを復元しています。',
);

1;
