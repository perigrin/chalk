# looking inside undef to read makes a container
use v5.44;
my $x;
my $there = $x->{a};
#: $x  HashRef
#: $there  Undef
