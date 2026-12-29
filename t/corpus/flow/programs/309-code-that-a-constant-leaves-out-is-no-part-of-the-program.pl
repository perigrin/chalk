# code that a constant leaves out is no part of the program
use v5.44;
use constant DEBUG => 0;
package Point { sub new { return bless {}, shift } }
package main;
if (DEBUG) { eval $ARGV[0] }
my $got = eval { Point->new->area };
#: $got  Undef
