# a sub that pushes moves what an index from the end names
use v5.44;
our @a;
sub add { push @a, []; return }
@a = ( 1, 2, 3 );
splice @a, 0, 1;
$a[-2] = {};
$a[-1] = 5;
add();
my $got = $a[-2];
#~ $got  ArrayRef | HashRef | Int | Undef
