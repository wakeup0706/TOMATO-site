package MT::Plugin::SortEntries;
use strict;
use warnings;
use MT::App;
use base qw(MT::Plugin);

use vars qw($VERSION $SCHEMA_VERSION);
$VERSION = '0.0.1';
$SCHEMA_VERSION = '0.1';

my $plugin = MT::Plugin::SortEntries->new({
    id => 'sortentries',
    key => __PACKAGE__,
    name => 'Sort Entries',
    version => $VERSION,
    description => '<__trans phrase="Simple sort of entries">',
    author_name => 'Tomohiro Okuwaki',
    author_link => 'http://www.tinybeans.net/blog/',
    plugin_link => 'http://www.tinybeans.net/blog/sort-entries.html',
    l10n_class => 'SortEntries::L10N',
    config_template => 'config.tmpl',
    settings => MT::PluginSettings->new([
        [ 'active', { Default => '', Scope => 'system' } ],
        [ 'active', { Default => '', Scope => 'blog' } ],
        [ 'json', { Default => '', Scope => 'system' } ],
        [ 'json', { Default => '', Scope => 'blog' } ],
    ]),

    object_classes => [ 'SortEntries::Object' ],
    schema_version => $SCHEMA_VERSION,
});
MT->add_plugin($plugin);

sub init_registry {
    my $plugin = shift;
    $plugin->registry({
        applications => {
            cms => {
                menus => {
                    'sortentries' => {
                        label => 'Sort Entries',
                        order => 210,
                    },
                    'sortentries:manage' => {
                        label => 'Manage',
                        order => 21010,
                        mode => 'list',
                        args => {
                        	"_type" => "sortentries",
                        },
#                         permission => 'edit_templates',
#                         ( MT->version_id ge '5.0' ? ( view  => [ "blog", "website", "system" ] ) : () ),
                    },
                    'sortentries:create' => {
                        label => 'Create',
                        order => 21020,
                        mode => 'edit_sortentries',
#                         permission => 'edit_templates',
#                         ( MT->version_id ge '5.0' ? ( view  => [ "blog", "website", "system" ] ) : () ),
                    },
                },
                methods => {
                    edit_sortentries => '$sortentries::SortEntries::CMS::mode_edit_sortentries',
                },
            },
        },
        object_types => {
            'sortentries' => 'SortEntries::Object',
        },
        listing_screens => {
            'sortentries' => {
                'primary' => 'title',
                'object_label_plural' => 'sortentries',
                'view' => 'blog',
                'default_sort_key' => 'id',
                'scope_mode' => 'none',
            },
        },
        list_properties => {
            'sortentries' => {
                'id' => {
	                'base' => '__virtual.id',
	                'order' => '100',
	                'display' => 'force',
                },
                'title' => {
	                'base' => '__virtual.id',
	                'label' => 'GroupTitle',
	                'order' => '200',
	                'display' => 'force',
	                'html_link' => sub {
					    my $prop = shift;
					    my ( $obj, $app, $opts ) = @_;
					    return $app->uri(
					        mode => 'edit_sortentries',
					        args => {
					            id => $obj->id,
					            blog_id => $obj->blog_id,
					        },
					    );
					},
                },
            },
        },
        tags => {
            block => {
                'SortEntries' => '$sortentries::SortEntries::Tag::handle_sort_entries',
                'SortEntriesList' => '$sortentries::SortEntries::Tag::handle_sort_entries_list',
            },
            function => {
                'SortEntriesID' => '$sortentries::SortEntries::Tag::handle_sort_entry_id',
                'SortEntriesTitle' => '$sortentries::SortEntries::Tag::handle_sort_entry_title',
                'SortEntriesExcerpt' => '$sortentries::SortEntries::Tag::handle_sort_entry_excerpt',
                'SortEntriesDate' => '$sortentries::SortEntries::Tag::handle_sort_entry_date',
            },
        },
        callbacks => {
            'MT::App::CMS::pre_run' => '$sortentries::SortEntries::CMS::cb_cms_pre_run',
#             'cms_edit.doco2_contentsset' =>
#                 '$sortentries::SortEntries::CMS::cb_edit_contentsset',
#             'cms_pre_save.doco2_contentsset' =>
#                 '$sortentries::SortEntries::CMS::cb_pre_save_contentsset',
            'cms_post_save.edit_sortentries' => '$sortentries::SortEntries::CMS::cb_pre_save_edit_sortentries',
#             'template_source.edit_sortentries' => '$sortentries::SortEntries::CMS::cb_template_source_edit_sortentries',
#             'blog_template_set_change' => \&prefs_init_on_inst,
        },
#         upgrade_functions => {
#             'sort_entries_prefs_init' => {
#                 priority => 9,
#                 code => \&prefs_init,
#             },
#         },
    });
}

# {
#     my @prefs = qw(
#         hokkaido aomori iwate miyagi akita yamagata fukushima ibaraki tochigi gunma
#         saitama chiba tokyo kanagawa niigata toyama ishikawa fukui yamanashi nagano
#         gifu shizuoka aichi mie shiga kyoto osaka hyogo nara wakayama
#         tottori shimane okayama hiroshima yamaguchi tokushima kagawa ehime kochi fukuoka
#         saga nagasaki kumamoto oita miyazaki kagoshima okinawa
#     );
#     sub prefs_init {
#         my $upd = shift;
#         my %args = @_;
#         my $model = MT->model('doco2_prefs');
#         my $plugin = MT->component('sort_entries');
#         my $id = $args{offset} || 1;
#         my $pref = $model->load($id);
#         if ( !$pref ) {
#             $pref = $model->new();
#         }
#         my $name = $plugin->translate($prefs[$id-1]);
#         $pref->name($name);
#         $pref->api_id(sprintf('%02d',$id));
#         $pref->save;
#         $id++;
#         if ( $id > 47 ) {
#             return 1;
#         }
#         return $id;
#     }
# }
# 
# sub prefs_init_on_inst {
#     return 1 unless ref(MT->instance) eq 'MT::App::Upgrader';
#     my %args = (offset => 1);
#     while( 1 ) {
#         $args{offset} = prefs_init('dummy',%args);
#         if ( $args{offset} == 1 ) {
#             return 1;
#         }
#     }
# }

1;
