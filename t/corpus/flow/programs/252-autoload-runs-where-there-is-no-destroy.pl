# AUTOLOAD runs where there is no DESTROY
use v5.44;
my $x = 1;
package Auto { our $AUTOLOAD; sub AUTOLOAD { $x = undef; return } }
my $o = bless {}, 'Auto';
undef $o;
#~ $x  Int | Undef
