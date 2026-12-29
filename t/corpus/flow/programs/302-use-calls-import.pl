# use calls import
use v5.44;
my $level;
package Conf {
    BEGIN { $INC{'Conf.pm'} = 1 }
    sub import { my ( $class, $want ) = @_; $level = $want; return }
}
package main;
use Conf [];
#~ $level  ArrayRef | Undef
