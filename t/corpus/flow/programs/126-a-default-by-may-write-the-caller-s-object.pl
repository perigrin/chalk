# a default by || may write the caller's object
use v5.44;
package Turns { use overload bool => sub { $_[0] = {}; 1 } }
sub f { my $p = shift || 1; return }
my $x = bless [], 'Turns';
f($x);
#~ $x  Blessed[Ref[Array]] | HashRef
