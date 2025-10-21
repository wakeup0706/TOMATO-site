package SortEntries::Object;
use strict;
use warnings;
use base qw(MT::Object);

__PACKAGE__->install_properties({
    column_defs => {
        'id' => 'integer not null auto_increment',
        'blog_id' => 'integer not null',
        'title' => 'string(255)',
        'excerpt' => 'text',
        'json' => 'string(255)',
        'sort_ids' => 'string(255)',
    },
    indexes => {
        id => 1,
        blog_id => 1,
    },
    child_of => 'MT::Blog',
    datasource => 'sortentries',
    primary_key => 'id',
    audit => 1,
});

1;
