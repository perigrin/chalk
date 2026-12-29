# s///ee is a string eval
use v5.44;
my $x    = 1;
my $code = '$x = []';
my $s    = 'a';
$s =~ s/a/$code/ee;
#: $x  Scalar
#: $s  Str
