# an escape in a string stands for another character
use v5.44;
my $tab = "\t" eq 't' ? 1 : [];
#: $tab  ArrayRef
my $hex = "\x41" eq 'x41' ? 1 : [];
#~ $hex  Int | ArrayRef
my $slash = "\\n" eq "\\\n" ? 1 : [];
#: $slash  ArrayRef
my $quote = 'it\'s' eq "it's" ? 1 : [];
#: $quote  Int
