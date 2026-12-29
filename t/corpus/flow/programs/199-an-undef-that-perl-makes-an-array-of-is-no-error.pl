# an undef that perl makes an array of is no error
use v5.44;
sub add ($list, $v) { push @$list, $v; return $list }
my $list = add(undef, 3);
#: $list  ArrayRef
