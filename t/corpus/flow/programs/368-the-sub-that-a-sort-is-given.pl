# the sub that a sort is given
use v5.44;
our $saw;
sub byp : prototype($$) { my ( $p, $q ) = @_; $saw = $p; return 0 }
my @s = sort byp [], [];
#~ $saw  ArrayRef | Undef
my $x = 1;
sub by_w { $x = []; return 0 }
my @t = sort by_w 1, 2;
#~ $x  ArrayRef | Str
my $code = sub { $x = 'abc'; return 0 };
@t = sort $code 1, 2;
#~ $x  ArrayRef | Str
