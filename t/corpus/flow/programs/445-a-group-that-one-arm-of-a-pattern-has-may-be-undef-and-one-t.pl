# a group that one arm of a pattern has may be undef, and one that is not there always is
# runs: h=3;w=4 | w=4;h=3 | x
use v5.44;
for my $line (@ARGV) {
    $line =~ m/h=([^;])|w=[^;]/;
    #: $1  Str | Undef
    #: $2  Undef
    my $area = $1 * 2;    # possible: Use of uninitialized value $1 in multiplication
    $area = $2 * 2;       # certain: Use of uninitialized value $2 in multiplication
}
