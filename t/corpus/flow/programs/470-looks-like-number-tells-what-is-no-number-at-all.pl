# looks_like_number tells what is no number at all
# runs: 1 | 2 | 3 | 4
use v5.44;
use Scalar::Util 'looks_like_number';
my $which = $ARGV[0];
my $x = $which == 1 ? 7 : $which == 2 ? [] : $which == 3 ? undef : 1.5;
if ( looks_like_number($x) ) {
    #: $x  Num
    my $twice = $x * 2;
}
else {
    #: $x  ArrayRef | Undef
    my $twice = 1;
}
