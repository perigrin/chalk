# in list context a match gives its groups
# runs: ab | b | c
use v5.44;
my ( $x, $y, $z ) = $ARGV[0] =~ /(a)?(b)/;
#: $x  Str | Undef
#: $y  Str | Undef
#: $z  Undef
