# a conversion is no result of the comparison
use v5.44;
package Name { use overload '""' => sub { 'a' }, fallback => 1 }
my $same = bless([], 'Name') eq 'b';
#~ $same  True | False
