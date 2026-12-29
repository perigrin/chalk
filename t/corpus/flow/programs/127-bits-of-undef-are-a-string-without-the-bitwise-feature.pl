# bits of undef are a string without the bitwise feature
use v5.44;
no feature 'bitwise';
no warnings;
my $bits = undef | undef;
#: $bits  Str
