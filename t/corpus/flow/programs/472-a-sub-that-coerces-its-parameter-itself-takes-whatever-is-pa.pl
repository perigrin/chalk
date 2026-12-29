# a sub that coerces its parameter itself takes whatever is passed
# runs: | abc
use v5.44;
no warnings;
sub half ($v) {
    #: $v  Str | Undef
    my $n = 0 + $v;
    return $n / 2;
}
half( $ARGV[0] );
