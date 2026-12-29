# s///r gives a copy and writes nothing
use v5.44;
my $n    = 10;
my $text = $n =~ s/0/x/r;
#: $text  Str
#: $n  Int
my $more = $n =~ tr/0/9/r;
#: $more  Str
#: $n  Int
