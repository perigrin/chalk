# the arm on which it matched has every group that must take part
# runs: w=3;h=4 | x
use v5.44;
for my $line (@ARGV) {
    $line =~ /w=(\d+);h=(\d+)/ or next;
    #: $1  Str
    #: $2  Str
    #: $3  Undef
}
