# a state variable is given its value once
use v5.44;
sub config {
    state $c = undef;
    if (defined $c) {
        #: $c  HashRef
        return $c;
    }
    $c = {};
    return $c;
}
config();
my $got = config();
#: $got  HashRef
