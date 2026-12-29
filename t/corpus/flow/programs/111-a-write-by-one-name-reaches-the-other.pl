# a write by one name reaches the other
use v5.44;
my $y = 1;
for my $e ($y) {
    if (defined $e) {
        $y = undef;
        #~ $e  Int | Undef
    }
}
