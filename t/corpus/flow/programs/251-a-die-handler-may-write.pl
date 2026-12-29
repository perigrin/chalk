# a die handler may write
use v5.44;
my $x = 1;
my $zero = 0;
local $SIG{__DIE__} = sub { $x = undef };
eval { my $y = 1 / $zero };
#~ $x  Int | Undef
