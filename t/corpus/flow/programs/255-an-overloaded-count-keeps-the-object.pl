# an overloaded count keeps the object
use v5.44;
package Count { use overload '++' => sub { $_[0]{n}++; return } }
my $o = bless { n => 1 }, 'Count';
++$o;
#: $o  Blessed[Ref[Hash]]
