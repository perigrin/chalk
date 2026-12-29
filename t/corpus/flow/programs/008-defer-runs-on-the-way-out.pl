# defer runs on the way out
use v5.44;
no warnings 'experimental::defer';
use feature 'defer';
my $x = 1;
{ defer { $x = [] } }
#: $x  ArrayRef
