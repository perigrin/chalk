# a return in an eval keeps what it wrote
use v5.44;
my $x = 1;
my $got = eval { $x = []; return {} };
#: $x  ArrayRef
#: $got  HashRef
