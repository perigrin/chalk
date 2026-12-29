# another sub may write a position
use v5.44;
my @a = ( 1, 'abc' );
my $clear = sub { $a[0] = undef };
$clear->();
#~ $a[0]  Str | Undef
