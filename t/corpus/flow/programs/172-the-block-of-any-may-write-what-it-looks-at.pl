# the block of `any` may write what it looks at
use v5.44;
use feature 'keyword_any';
no warnings 'experimental::keyword_any';
my $x = 1;
my $found = any { $_ = []; 1 } $x;
#~ $x  Int | ArrayRef
