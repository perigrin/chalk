# a test of an element holds for one turn of the loop
use v5.44;
my %h = (a => 1, b => undef);
for my $k ('a', 'b') {
    #: $h{$k}  Int | Undef
    if (defined $h{$k}) {
        #: $h{$k}  Int
    }
}
