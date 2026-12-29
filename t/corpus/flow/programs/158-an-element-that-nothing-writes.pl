# an element that nothing writes
use v5.44;
my %opt = (colour => 'red');
my $got = $opt{color};
#: $got  Undef
