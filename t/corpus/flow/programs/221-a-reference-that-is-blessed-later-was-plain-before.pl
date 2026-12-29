# a reference that is blessed later was plain before
use v5.44;
package Plain { use overload '+' => sub { return [] } }
my $r = [];
my $n = $r + 1;
bless $r, 'Plain';
my $m = $r + 1;
#~ $n  Int | Inf | ArrayRef
#: $m  ArrayRef
