# an array returned in scalar context is its count
use v5.44;
sub f { my @a = ([], []); return @a }
my $n = f();
#: $n  Int
