# the step of a for (;;) comes after next and before the test
use v5.44;
my $x = 1;
for ( my $i = 0; $i < 3; $x = [], $i++ ) {
    #: $x  Int | ArrayRef
    next if $i;
    $x = 'a';
}
#~ $x  Int | ArrayRef
