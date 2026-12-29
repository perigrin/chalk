# a list is not known until it is put there again
use v5.44;
sub more { push @{ $_[0] }, []; return }
my @a = (1);
more( \@a );
$a[0] = 'abc';
my ($p) = @a;
#~ $p  ArrayRef | Str | Undef
@a = (1);
my ($q) = @a;
#: $q  Int
