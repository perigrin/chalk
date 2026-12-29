# another name that shifts the array
use v5.44;
my @a = ( 1, [] );
my $r = \@a;
shift @$r;
my ($p) = @a;
#~ $p  Int | ArrayRef | Undef
