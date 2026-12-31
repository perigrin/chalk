# ABOUTME: A small program to try the count on: each sub stands for one kind of call.
# ABOUTME: both2 and viag write to a place that two ways lead to. test, rec and cb test or call their argument.
use v5.44;
our $g = {};
sub leaf ($n) { return $n + 1 }
sub test ($n) { return defined $n ? 1 : 2 }
sub both2 ($p, $q) { $p->{a} = 1; return $q->{a} }
sub viag ($p) { $p->{b} = 1; return $g->{b} }
sub ro ($p, $q) { return $p == $q }
sub rec ($n) { return $n < 1 ? 0 : rec($n - 1) }
sub cb ($f) { return $f->(1) }
leaf(1); leaf(2); leaf(3);
test(1);
my %h; both2(\%h, \%h);
my (%i, %j); both2(\%i, \%j);
viag($g);
ro(\%h, \%h);
rec(5); cb(sub { 1 });
