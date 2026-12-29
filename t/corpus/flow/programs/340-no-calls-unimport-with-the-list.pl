# no calls unimport with the list
use v5.44;
my $level;
package Conf { BEGIN { $INC{'Conf.pm'} = 1 } sub unimport { my ( $class, $want ) = @_; $level = $want; return } }
package main;
no Conf [];
#~ $level  ArrayRef | Undef
