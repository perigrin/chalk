# a sub that shifts the array
use v5.44;
my @a = ( 1, [] );
sub next_of ($list) { return shift @$list }
my $got = next_of( \@a );
my ($p) = @a;
#~ $got  Int | ArrayRef | Undef
#~ $p  Int | ArrayRef | Undef
