# a truth test may write the object it tests
use v5.44;
package Test { use overload bool => sub { $_[0] = {}; 1 } }
my $o = bless [], 'Test';
if ($o) { }
#~ $o  Blessed[Ref[Array]] | HashRef
