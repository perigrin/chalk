# a pattern in a variable may have groups
use v5.44;
my $re = qr/(x)|y/;
my ($v) = 'y' =~ $re;
#~ $v  Str | Undef
my ( $first, $sep ) = split $re, 'ayb';
#~ $sep  Str | Undef
my ( $one, $two ) = split /(?<comma>,)|;/, 'a;b';
#~ $two  Str | Undef
