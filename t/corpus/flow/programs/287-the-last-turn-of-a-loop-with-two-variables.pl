# the last turn of a loop with two variables
use v5.44;
my @subs;
for my ($p, $q) (1, 2, 3) { push @subs, sub { $q } }
my @got = map { $_->() } @subs;
my $last = pop @got;
#~ $last  Undef | Int
