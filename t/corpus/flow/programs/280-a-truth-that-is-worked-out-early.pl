# a truth that is worked out early
use v5.44;
my $done = !1;
#: $done  False
my $less = 1 < 2;
#: $less  True
my $order = 1 <=> 'nan';
#: $order  Undef
