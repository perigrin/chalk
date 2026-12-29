# a name before a fat comma need not be a key
use v5.44;
sub none { return }
my %h = ( k => none(), a => 'b', b => [], 'z' );
#~ $h{b}  ArrayRef | Str | Undef
my %g = ( k => 1, a => [] );
#~ $g{a}  ArrayRef | Undef
