# an overload may write what is followed or measured
use v5.44;
package Out {
    use overload '@{}' => sub { $_[0] = {}; [1] }, '""' => sub { $_[0] = []; 'abc' };
}
my $o = bless {}, 'Out';
my @all = @$o;
#~ $o  Blessed[Ref[Hash]] | HashRef
my $p = bless {}, 'Out';
my $n = length $p;
#~ $p  Blessed[Ref[Hash]] | ArrayRef
