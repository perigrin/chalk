# a method of a Scalar that is a handle
# runs: | 1
use v5.44;
package R { sub new { return bless {}, shift } sub fileno { return [] } }
package main;
eval { die @ARGV ? R->new : \*STDERR };
my $got = $@->fileno;
#~ $got  ArrayRef | Int | Undef
