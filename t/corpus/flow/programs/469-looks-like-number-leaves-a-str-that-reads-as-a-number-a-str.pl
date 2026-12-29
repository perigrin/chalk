# looks_like_number leaves a Str that reads as a number a Str
# runs: | 3.0 | abc
use v5.44;
use Scalar::Util 'looks_like_number';
my $x = $ARGV[0];
if ( looks_like_number($x) ) {
    #: $x  Str
    my $twice = $x * 2;
}
else {
    #: $x  Str | Undef
    my $twice = 1;
}
