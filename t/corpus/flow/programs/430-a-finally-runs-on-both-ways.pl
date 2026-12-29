# a finally runs on both ways
# runs: | 1
use v5.44;
use feature 'try';
no warnings 'experimental';
my ( $x, $seen ) = ( 1, 1 );
try { die "no\n" if @ARGV; $x = 'a' }
catch ($e) { $x = [] }
finally { $seen = $x; $x = {} }
#: $seen  Str | ArrayRef
#: $x  HashRef
