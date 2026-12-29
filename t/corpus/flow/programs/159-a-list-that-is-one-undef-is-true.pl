# a list that is one undef is true
use v5.44;
sub find { return undef }
my $taken = 'no';
if (my @found = find()) { $taken = [] }
#: $taken  ArrayRef
