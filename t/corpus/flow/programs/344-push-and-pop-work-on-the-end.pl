# push and pop work on the end
use v5.44;
my @s;
push @s, 1;
push @s, [];
my $top = pop @s;
#: $top  ArrayRef
unshift @s, 'abc';
my ( $p, $q, $past ) = @s;
#: $p  Str
#: $q  Int
#: $past  Undef
