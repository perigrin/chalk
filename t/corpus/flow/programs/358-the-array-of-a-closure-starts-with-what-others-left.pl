# the array of a closure starts with what others left
use v5.44;
my @a = (1);
my $read = sub { my ($p) = @a; return $p };
@a = ( [] );
my $got = $read->();
#~ $got  ArrayRef | Int | Undef
