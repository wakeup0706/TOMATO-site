package SortEntries::CMS;
use strict;
use warnings;
use SortEntries::Plugin;
use SortEntries::Object;

sub mode_list_sortentries {
    my $app = shift;
    my %param;
    
    my $blog_id = $app->param('blog_id');

    my @sortentries = SortEntries::Object->load({ blog_id => $blog_id });
    
    $param{sortentries} = \@sortentries;
    
    $param{object_type} = 'sortentries';

    return $app->load_tmpl('list_sortentries.tmpl', \%param);
}

sub mode_edit_sortentries {
    my $app = shift;
    my %param;
    
    my $blog_id = $app->param('blog_id');
    my $id = $app->param('id');
    my $saved = $app->param('saved');
    my $conf = &SortEntries::Plugin::get_configs($blog_id);
    my $json_cof = &SortEntries::Plugin::select_config($conf, 'json');

    $param{id} = $id if $id;
    $param{saved} = $saved if $saved;
    $param{json} = $json_cof if $json_cof;

    if ($id) {
        my $sortentries = SortEntries::Object->load({ id => $id });
        my $title = $sortentries->title;
        my $excerpt = $sortentries->excerpt;
        my $json_obj = $sortentries->json;
        my $sort_ids = $sortentries->sort_ids;
        
        $param{title} = $title if $title;
        $param{excerpt} = $excerpt if $excerpt;
        $param{json} = $json_obj if $json_obj;
        $param{sort_ids} = $sort_ids if $sort_ids;
    } else {
        $param{new_object} = 1;
    }

# $app->log('mode_edit_sortentries:blog_id = ' . $blog_id);

    
    return $app->load_tmpl('edit_sortentries.tmpl', \%param);
}

1;
