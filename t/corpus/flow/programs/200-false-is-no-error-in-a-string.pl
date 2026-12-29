# false is no error in a string
use v5.44;
my $big = 1 > 3;
my $text = "flag: [$big]";
#: $text  Str
