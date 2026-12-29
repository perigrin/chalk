# a function named at run time or a default
use v5.44;
no strict 'refs';
sub cmd_go { return [] }
sub usage { return 1 }
my $c = 'go';
my $code = $c ? \&{"cmd_$c"} : \&usage;
my $got = $code->();
#: $got  Scalar
