# the targets of a list are picked before any is written
use v5.44;
my $r = { n => 1 };
my $old = $r;
($r, $r->{n}) = ({ n => 'x' }, []);
#~ $r->{n}  Str | Undef
#: $old->{n}  ArrayRef
