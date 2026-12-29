# a reference to an element makes the element
use v5.44;
my %h = (a => 1);
my $r = \$h{b};
my ($p, $q) = map { $_ } @h{qw(a b)};
#~ $q  Int | Undef
