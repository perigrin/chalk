# a reference as a hash key is no longer one
use v5.44;
my $r = [1, 2];
#! $r  Str
my %seen = ($r => 1);
my ($key) = keys %seen;
#~ $key  Str | Undef
