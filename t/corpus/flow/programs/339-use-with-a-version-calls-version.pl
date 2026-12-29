# use with a version calls VERSION
use v5.44;
my $level;
package Conf { BEGIN { $INC{'Conf.pm'} = 1 } sub VERSION { $level = []; return 1 } }
package main;
use Conf 1.0 ();
#~ $level  ArrayRef | Undef
