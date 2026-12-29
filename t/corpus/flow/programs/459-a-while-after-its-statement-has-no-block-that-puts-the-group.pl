# a while after its statement has no block that puts the groups back
# runs: 1234567 | 12
use v5.44;
my $n = $ARGV[0];
1 while $n =~ s/^(\d+)(\d{3})/$1,$2/;
#: $1  Str | Undef
