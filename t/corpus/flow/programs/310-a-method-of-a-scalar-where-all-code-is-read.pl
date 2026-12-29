# a method of a Scalar where all code is read
# runs: | 1
use v5.44;
package Bad   { sub new { return bless {}, shift } sub code { return 1 } }
package Worse { sub new { return bless {}, shift } sub code { return [] } }
package main;
eval { die @ARGV ? Bad->new : Worse->new };
my $code = $@->code;
#: $code  Int | ArrayRef
