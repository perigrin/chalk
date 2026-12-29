# every class has can
use v5.44;
package Has { sub m { } }
my $code = Has->can('m');
#~ $code  CodeRef | Undef | False
