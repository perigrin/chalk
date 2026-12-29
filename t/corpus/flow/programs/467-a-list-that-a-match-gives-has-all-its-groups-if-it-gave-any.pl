# a list that a match gives has all its groups, if it gave any
# runs: h=2;w=3; | w=3 | h=5;w=
use v5.44;
for my $line (@ARGV) {
    my ( $h, $w ) = $line =~ /h=(\d+);w=(\d+)?/ or next;
    #: $h  Str
    #: $w  Str | Undef
}
