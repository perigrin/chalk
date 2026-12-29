# a call that never returns has no value
use v5.44;
sub stop { die "stop\n" }
my $x = 1;
eval {
    $x = stop();
    #: $x  None
};
#: $x  Int
