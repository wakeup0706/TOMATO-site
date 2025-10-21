package InvalidateCodeMirror::CMS;

use strict;
use warnings;

sub invalidate_codemirror {
    my ($cb, $app, $template) = @_;

    if (MT->version_number >= 5.1) {
        my $old = <<HERE;
<mt:setvarblock name="html_head" append="1">
HERE
        $old = quotemeta($old);

        my $new = <<HERE;
<mt:setvarblock name="html_head" append="1">
<style>
#textarea-enclosure {
    -moz-border-radius: 3px;
    border-width: 1px;
}
</style>
</mt:setvarblock>
<mt:setvarblock name="html_head" append="1">
HERE
        $$template =~ s/$old/$new/;

        my $old = <<HERE;
<script type="text/javascript" src="<\$mt:var name="static_uri"\$>codemirror/js/codemirror.js?v=<mt:var name="mt_version_id" escape="URL">"></script>
HERE
        $old = quotemeta($old);

        $$template =~ s/$old//;

        $old = <<HERE;
    <div id="template-editor-toolbar" class="template editor-toolbar toolbar">
      <button type="button" id="syntaxon" class="command-highlight-on toolbar button active" title="Syntax Hightlight On"><span class="button-label">Syntax Hightlight On</span></button><button type="button" id="syntaxoff" class="command-highlight-off toolbar button" title="Syntax Hightlight Off"><span class="button-label">Syntax Hightlight Off</span></button>
    </div>
HERE
        $old = quotemeta($old);

        $$template =~ s/$old//;
    } elsif (MT->version_number >= 5.01) {
        my $old = <<HERE;
        <textarea tabindex="3" class="monospace" spellcheck="false" name="text" id="text" cols="" rows="" mt:watch-change="1" mt:editor="codemirror" mt:editor-options="lang:<mt:var name="template_lang"> autocomplete:off" /><mt:var name="text" escape="html"></textarea>
HERE
        $old = quotemeta($old);

        my $new = <<HERE;
<textarea tabindex="3" style="font-size:12px;" class="monospace" spellcheck="false" name="text" id="text" cols="" rows="30" /><mt:var name="text" escape="html"></textarea>
HERE
        $$template =~ s/$old/$new/;
    }
}

1;
