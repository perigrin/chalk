# a sub that was not called
use v5.44;
my $limit = sub { return 5 };
#! $limit  Num
my $over = $limit > 3;
