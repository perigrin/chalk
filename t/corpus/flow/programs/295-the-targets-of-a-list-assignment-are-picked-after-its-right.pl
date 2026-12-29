# the targets of a list assignment are picked after its right side
use v5.44;
my $old = { n => 1 };
my $t   = $old;
( $t->{n} ) = do { $t = { n => 2 }; 'abc' };
#~ $old->{n}  Int | Undef
#: $t->{n}  Str
