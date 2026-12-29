# a constant test at the end of a sub
use v5.44;
use constant DEBUG => 0;
sub f { my $r = []; my $s = $r; if (DEBUG) { return 'abc' } }
my $got = f();
#: $got  Int
sub g { my $r = shift; my $s = $r; DEBUG && return 'abc' }
my $and = g( [] );
#: $and  Int
sub h { my $r = []; my $s = $r; }
my $without = h();
#: $without  ArrayRef
