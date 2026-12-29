# text with an object in it need not be text
use v5.44;
package Html { use overload '.' => sub ($self, @) { return [$self] } }
my $o = bless {}, 'Html';
my $line = "a $o";
#: $line  ArrayRef
