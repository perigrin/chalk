# an accessor called as a function makes a container
use v5.44;
package P { sub name { return $_[0]{name} } }
my $u;
P::name($u);
#~ $u  Undef | HashRef
