package MT::Plugin::ConvertHanZen;
use base 'MT::Plugin';

use strict;

use MT::Plugin;
use MT;
use MT::Template::Context;
use Unicode::Japanese;

# show plugin information to main menu
my $plugin = __PACKAGE__->new({
    name => 'Convert Hankaku Zenkaku',
    version => '1.10',
    author_name => '<__trans phrase="WebSig24/7 MT4 Devision, H.Fujimoto">',
    author_link => 'http://www.h-fj.com/blog/',
    doc_link => 'http://www.h-fj.com/blog/mt5plgdoc/converthanzen.php',
    description => '<__trans phrase="This is modifier plugin to convert half size character and full size character into mutually.">',
    l10n_class => 'ConvertHanZen::L10N',
});
MT->add_plugin($plugin);

# add tag
sub init_registry {
    my $plugin = shift;
    my $reg = {
        tags => {
            modifier => {
                conv_hz => \&convert_han_zen,
            },
        },
    };
    $plugin->registry($reg);
}

# Convert hankaku / zenkaku
sub convert_han_zen {
    my ($text, $arg, $ctx) = @_;
    my %conv_table = (
        'A' => 'h2z',
        'a' => 'z2h',
        'N' => 'h2zNum',
        'n' => 'z2hNum',
        'L' => 'h2zAlpha',
        'l' => 'z2hAlpha',
        'S' => 'h2zSym',
        's' => 'z2hSym',
        'K' => 'h2zKana',
        'k' => 'z2hKana',
        'H' => 'kata2hira',
        'h' => 'hira2kata',
    );

    my $charset = lc(MT->config->PublishCharset);
    $charset = 'utf8' if ($charset eq 'utf-8');
    my $t = Unicode::Japanese->new($text, $charset);
    for (my $i = 0; $i < length($arg); $i++) {
        my $mode = substr($arg, $i, 1);
        my $func = $conv_table{$mode};
        $t->$func;
    }
    if ($charset eq 'utf8') {
        $text = $t->getu();
    }
    else {
        $text = $t->conv($charset);
    }
    return $text;
}

1;
