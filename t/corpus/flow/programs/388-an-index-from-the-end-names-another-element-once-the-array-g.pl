# an index from the end names another element once the array grows
use v5.44;
our @a;
sub fill { @a = ( 5, 6 ); return }
fill();
$a[-2] = [];
$a[3] = 'x';
my $got = $a[-2];
#~ $got  ArrayRef | Str | Undef
