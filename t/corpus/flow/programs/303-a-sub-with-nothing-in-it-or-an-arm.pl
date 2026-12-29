# a sub with nothing in it, or an arm
# runs: 1 | 0
use v5.44;
sub nothing { }
my $none = nothing();
#: $none  Undef
sub arm ($n) { if ( $n > 0 ) { } }
my $got = arm( $ARGV[0] );
#: $got  False | Undef
