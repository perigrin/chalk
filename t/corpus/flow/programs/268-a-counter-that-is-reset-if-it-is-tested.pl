# a counter that is reset if it is tested
use v5.44;
my ($ok, $fails) = (1);
$fails = 0 if !$ok && ++$fails >= 3;
#~ $fails  Undef | Int | Inf
