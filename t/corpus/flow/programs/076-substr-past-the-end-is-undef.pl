# substr past the end is undef
# runs: | a
use v5.44;
no warnings 'substr';
my $s = 'abc';
my $part = substr $s, @ARGV ? 1 : 9;
#: $part  Str | Undef
