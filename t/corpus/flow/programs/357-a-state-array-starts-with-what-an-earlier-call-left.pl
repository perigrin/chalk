# a state array starts with what an earlier call left
use v5.44;
sub f { state @a; my ($p) = @a; push @a, []; return $p }
f();
my $got = f();
#~ $got  ArrayRef | Undef
sub config { state @list = (1); my ($first) = @list; $list[0] = []; return $first }
config();
my $again = config();
#~ $again  ArrayRef | Int | Undef
