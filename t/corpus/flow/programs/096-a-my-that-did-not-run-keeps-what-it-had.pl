# a my that did not run keeps what it had
use v5.44;
sub d ($n) { my $v = 1 if $n; my $o = $v; $v = []; return $o }
d(0);
my $got = d(0);
#~ $got  Undef | Int | ArrayRef
