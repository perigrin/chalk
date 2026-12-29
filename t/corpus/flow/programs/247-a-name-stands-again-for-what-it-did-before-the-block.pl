# a name stands again for what it did before the block
use v5.44;
my @rows = ({ id => 7, cols => ['a'] });
for (@rows) {
    my @c = map { uc } $_->{cols}->@*;
    #: $_  HashRef
}
