# undef read as an array
use v5.44;
my $r;
my @all = @$r;    # certain: Can't use an undefined value as an ARRAY reference
