package SortEntries::Tag;
use strict;
use warnings;
use utf8;
use MT::Entry;
use MT::Util qw( format_ts );
use SortEntries::Object;


#
# <mt:SortEntries id="n"></mt:SortEntries>
#
sub handle_sort_entries {
    my ($ctx, $args, $cond) = @_;
    my $app = MT->instance();
    
    # Get sort_id
    my $id = $args->{id}
        or return $ctx->error('Set the "id" modifier.');
    
    # Make array sort_ids
    my $sortentries = SortEntries::Object->load({ id => $id });
    my @sort_ids = split /\,/, $sortentries->sort_ids;
    my $count = scalar @sort_ids;

    my $res = '';
    my $builder = $ctx->stash('builder');
    my $tokens = $ctx->stash('tokens');
    my $vars = $ctx->{__stash}{vars} ||= {};
    
    for (my $i = 0; $i < $count; $i++) {
        my $entry = MT::Entry->load({ id => $sort_ids[$i]});
        local $vars->{__first__} = !$i;
        local $vars->{__last__} = ($i == ($count - 1));
        local $vars->{__odd__} = ($i % 2) == 0;
        local $vars->{__even__} = ($i % 2) == 1;
        local $vars->{__counter__} = $i + 1;
        local $ctx->{__stash}{entry} = $entry;
        defined(my $out = $builder->build($ctx, $tokens, $cond))
            or next;
        $res .= $out;
    }
    return $res;
}

# 
# <mt:SortEntriesList></mt:SortEntriesList>
# 
sub handle_sort_entries_list {
    my ($ctx, $args, $cond) = @_;
    my $app = MT->instance();
    
    my $blog = $ctx->stash('blog');
    
    # Make array sort_ids
    my @sortentries = SortEntries::Object->load({ blog_id => $blog->id },
                                                { sort => 'id',
                                                  direction => 'descend' });
    my $count = scalar @sortentries;
    
    my $res = '';
    my $builder = $ctx->stash('builder');
    my $tokens = $ctx->stash('tokens');
    my $vars = $ctx->{__stash}{vars} ||= {};
    
    for (my $i = 0; $i < $count; $i++) {
        local $vars->{__first__} = !$i;
        local $vars->{__last__} = ($i == ($count - 1));
        local $vars->{__odd__} = ($i % 2) == 0;
        local $vars->{__even__} = ($i % 2) == 1;
        local $vars->{__counter__} = $i + 1;
        local $ctx->{__stash}{sortentries} = $sortentries[$i];
        defined(my $out = $builder->build($ctx, $tokens, $cond))
            or return $ctx->error($builder->errstr);
        $res .= $out;
    }
    return $res;
}

# 
# <mt:SortEntriesID />
# 
sub handle_sort_entry_id {
    my ($ctx, $args) = @_;
    
    my $sortentries = $ctx->stash('sortentries');
    my $id = $sortentries->id;
    
    return $id;
}

# 
# <mt:SortEntriesTitle />
# 
sub handle_sort_entry_title {
    my ($ctx, $args) = @_;
    
    my $sortentries = $ctx->stash('sortentries');
    my $title = $sortentries->title;
    
    return $title;
}

# 
# <mt:SortEntriesExcerpt />
# 
sub handle_sort_entry_excerpt {
    my ($ctx, $args) = @_;
    
    my $sortentries = $ctx->stash('sortentries');
    my $excerpt = $sortentries->excerpt;
    
    return $excerpt;
}

# 
# <mt:SortEntriesDate />
#  Modifier : created_on="1"
#           : modified_on="1"
# 
sub handle_sort_entry_date {
    my ($ctx, $args) = @_;
    
    my $arg_created = $args->{created_on};
    my $arg_modified = $args->{modified_on};
    
    my $blog = $ctx->stash('blog');
    
    my $sortentries = $ctx->stash('sortentries');
    my $created_on = $sortentries->created_on;
    my $modified_on = $sortentries->modified_on;
    
    my $date;
    if ($arg_created) {
        $date = format_ts('%Y年%m月%d日', $created_on);
    } elsif ($arg_modified) {
        $date = format_ts('%Y年%m月%d日', $modified_on);
    }
    return $date;
}

1;
