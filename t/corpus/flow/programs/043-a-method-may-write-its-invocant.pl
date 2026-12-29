# a method may write its invocant
use v5.44;
sub Self::become { $_[0] = {} }
my $o = bless [], 'Self';
#: $o  Blessed[Ref[Array]]
$o->become;
#~ $o  Blessed[Ref[Array]] | HashRef
