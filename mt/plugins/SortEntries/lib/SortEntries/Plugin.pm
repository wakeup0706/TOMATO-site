package SortEntries::Plugin;
use strict;
use warnings;
use MT;

##### Get plugin settings [start] #####
sub get_configs {
    my ($ctx_blog) = @_;
    my $blog_id = ref($ctx_blog) ? $ctx_blog->id : $ctx_blog;
    my $plugin = MT->component('sortentries');
    my $configs = {blog=>{},sys=>{}};
    $plugin->load_config($configs->{blog},'blog:' . $blog_id);
    $plugin->load_config($configs->{sys},'system');
    return $configs;
}
sub select_config {
    my ($configs,$key) = @_;
    if( defined($configs->{blog}{$key}) && $configs->{blog}{$key} ne '' ) {
        return $configs->{blog}{$key};
    }
    if( defined($configs->{sys}{$key}) ) {
        return $configs->{sys}{$key};
    }
    return '';
}
##### Get plugin settings [ end ] #####


# ##### Save Comment objects [start] #####
# sub cb_comment_pre_save {
#     my ($cb, $obj, $original) = @_;
#     my $app = MT->instance();
#     
#     my $comment_id = $obj->id;
#     my $blog_id = $obj->blog_id;
#     
#     my $conf = get_configs($blog_id);
#     my $active = select_config($conf, 'active');
#     return unless $active;
#     
#     my $mailform = $app->param('mailform');
#     my $extension = $app->param('extension');
#     
#     $obj->mailform(1) if $mailform;
#     $obj->extension(1) if $extension;
#     
#     return $obj;
# }
# ##### Save Comment objects [ end ] #####
# 
# 
# ##### Save Mailform and Extension objects [start] #####
# sub cb_comment_post_save {
#     my ($cb, $obj, $original) = @_;
#     my $app = MT->instance();
# 
#     # Get value
#     my $blog_id = $obj->blog_id;
#     my $entry_id = $obj->entry_id;
#     my $comment_id = $obj->id; 
# 
#     # Get setting
#     my $conf = get_configs($blog_id);
#     my $active = select_config($conf, 'active');
#     return unless $active;
#     my $keys = select_config($conf, 'keys');
#     my @keys = split /\s+/, $keys;    
# 
#     # Get parameter
#     my $privacy = $app->param('privacy');
#     my $author_kana = $app->param('author_kana');
#     my $sex = $app->param('sex');
#     my $company = $app->param('company');
#     my $department = $app->param('department');
#     my $postcode = $app->param('postcode');
#     my $prefecture = $app->param('prefecture');
#     my $address_1 = $app->param('address_1');
#     my $address_2 = $app->param('address_2');
#     my $address_3 = $app->param('address_3');
#     my $tel = $app->param('tel');
#     my $fax = $app->param('fax');
#     return unless ($company || $department || $postcode || $prefecture || $address_1 || $address_2 || $address_3 || $tel || $fax || @keys);
# 
#     # Save Mailform object
#     if ($company || $department || $postcode || $prefecture || $address_1 || $address_2 || $address_3 || $tel || $fax) {
#         my $mailform = CommentDeMailform::Mailform->new;
#         $mailform->blog_id($blog_id);
#         $mailform->entry_id($entry_id);
#         $mailform->comment_id($comment_id);
#         $mailform->privacy($privacy);
#         $mailform->author_kana($author_kana);
#         $mailform->sex($sex);
#         $mailform->company($company);
#         $mailform->department($department);
#         $mailform->postcode($postcode);
#         $mailform->prefecture($prefecture);
#         $mailform->address_1($address_1);
#         $mailform->address_2($address_2);
#         $mailform->address_3($address_3);
#         $mailform->tel($tel);
#         $mailform->fax($fax);
#         $mailform->save or die 'Can not saved.';
#     }
#     
#     # Save Extension object
#     if (@keys) {
#         for my $key (@keys) {
#             my $extension = CommentDeMailform::Extension->new;
#             my $value = $app->param($key);
#             $extension->blog_id($blog_id);
#             $extension->entry_id($entry_id);
#             $extension->comment_id($comment_id);
#             $extension->key($key);
#             $extension->value($value);
#             if ($value) {
#                 $extension->save or die 'Can not saved.';
#             }
#         }
#     }
# }
# ##### Save Mailform and Extension objects [ end ] #####
# 
# 
# ##### Delete Comment Object [start] #####
# sub cb_post_delete_comment {
#     my ($cb, $app, $obj) = @_;
#     my $comment_id = $obj->id;
#     CommentDeMailform::Mailform->remove({ comment_id => $comment_id });
#     CommentDeMailform::Extension->remove({ comment_id => $comment_id });
# }
# ##### Delete Comment Object [ end ] #####
# 
# 
# ##### template_param.edit_comment [start] #####
# sub cb_template_param_edit_comment {
#     my ($cb, $app, $param, $tmpl) = @_;
#     return unless UNIVERSAL::isa($tmpl, 'MT::Template');
# 
#     # Get value
#     my $blog_id = $param->{'blog_id'};
#     my $comment_id = $param->{'id'};
#     
#     my $comment_mailform = $param->{'mailform'};
#     return unless $comment_mailform;
#     
#     # Get setting
#     my $conf = get_configs($blog_id);
#     my $active = select_config($conf, 'active');
#     return unless $active;
#     my $keys = select_config($conf, 'keys');
#     my @keys = split /\s+/, $keys;
# 
#     my ($innerHTML, $label, $nodeset);
#     my $pointer_field = $tmpl->getElementById('text');
# 
#     # Make Mailform node
#     my $mailform = CommentDeMailform::Mailform->load({ comment_id => $comment_id });
#     
#     $label = '<__trans_section component="sortentries"><__trans phrase="comment_type"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'mailform', label => $label });
#     $nodeset->innerHTML('<__trans_section component="sortentries"><__trans phrase="mailform"></__trans_section>');
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="privacy"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'privacy', label => $label });
#     $innerHTML = $mailform->privacy;
#     if ($innerHTML) {
#         $innerHTML = '同意する';
#     }
#     $nodeset->innerHTML($innerHTML);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="author_kana"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'author_kana', label => $label });
#     $nodeset->innerHTML($mailform->author_kana);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="sex"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'sex', label => $label });
#     $innerHTML = $mailform->sex;
#     if ($innerHTML == 1) {
#         $innerHTML = '男性';
#     } elsif ($innerHTML == 2) {
#         $innerHTML = '女性';
#     }
#     $nodeset->innerHTML($innerHTML);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="company"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'company', label => $label });
#     $nodeset->innerHTML($mailform->company);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="department"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'department', label => $label });
#     $nodeset->innerHTML($mailform->department);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="postcode"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'postcode', label => $label });
#     $nodeset->innerHTML($mailform->postcode);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="prefecture"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'prefecture', label => $label });
#     $nodeset->innerHTML($mailform->prefecture);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="address_1"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'address_1', label => $label });
#     $nodeset->innerHTML($mailform->address_1);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="address_2"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'address_2', label => $label });
#     $nodeset->innerHTML($mailform->address_2);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="address_3"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'address_3', label => $label });
#     $nodeset->innerHTML($mailform->address_3);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="tel"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'tel', label => $label });
#     $nodeset->innerHTML($mailform->tel);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     $label = '<__trans_section component="sortentries"><__trans phrase="fax"></__trans_section>';
#     $nodeset = $tmpl->createElement('app:setting', { id => 'fax', label => $label });
#     $nodeset->innerHTML($mailform->fax);
#     $tmpl->insertBefore($nodeset, $pointer_field); 
# 
#     
#     # Make Extension node    
#     for my $key (@keys) {
#         my $value;
#         my @extension = CommentDeMailform::Extension->load({ comment_id => $comment_id, key => $key });
#         for my $extension (@extension) {
#             $value = $extension->value;
#         }
#         $innerHTML = $value;
#         $label = $key;
#         $nodeset = $tmpl->createElement('app:setting', { id => $key, label => $label });
#         $nodeset->innerHTML($innerHTML);
#         $tmpl->insertBefore($nodeset, $pointer_field);
#     }
# }
# ##### template_param.edit_comment [ end ] #####
# 
# 
# ##### template_source.(list_comment, edit_comment) [start] #####
# sub cb_template_source_mailform {
#     my ($cb, $app, $tmpl_ref) = @_;
# 
#     # Get value
#     my $blog_id = $app->param('blog_id');
#         
#     # Get setting
#     my $conf = get_configs($blog_id);
#     my $active = select_config($conf, 'active');
#     return unless $active;
#     
#     my $mailform_js = <<'EOT';
# <mt:SetVarBlock name="js_include" append="1">
# <script type="text/javascript">
# jQuery(function(){
#     var list_mailform;
#     var url = location.href;
#     if (url.match(/filter=mailform/)) {
#         list_mailform = 1;
#     } else if (jQuery('#mailform-field').length) {
#         list_mailform = 1;
#     }
#     if (list_mailform) {
#         jQuery('#menu-feedback ul li:eq(0) a').css({
#             'background-color':'transparent',
#             'color':'#7B7C7D'
#         });
#         jQuery('#menu-feedback ul li:eq(2) a').addClass('current');
#         jQuery('#filter-text-val').text('<__trans_section component="sortentries"><__trans phrase="mailform"></__trans_section>');
#     }
# });
# </script>
# </mt:SetVarBlock>
# EOT
# 
#     $$tmpl_ref = $mailform_js . $$tmpl_ref;
# }
# ##### template_source.(list_comment, edit_comment) [ end ] #####

1;
