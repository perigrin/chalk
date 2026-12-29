# an unseen value may be of a class known to break the contract
# runs: int | object
use v5.44;
use Unseen;
package Column { use overload '==' => sub ($self, @) { return { is => 7 } } }
my $n = Unseen::value();
my $same = $n == 7;
#~ $same  True | False | Int | Blessed[Ref] | HashRef
