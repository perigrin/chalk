# a match of many turns gives the first ones too
# runs: a=1;b=2 | c
use v5.44;
for my $line (@ARGV) {
    my ( $key, $value, $next ) = $line =~ /(\w)=(\d)/g or next;
    #: $key  Str
    #: $value  Str
    #~ $next  Str | Undef
}
