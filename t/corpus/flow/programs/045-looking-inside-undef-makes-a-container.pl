# looking inside undef makes a container
use v5.44;
my $x;
my $there = exists $x->{a}{b};
#: $x  HashRef
