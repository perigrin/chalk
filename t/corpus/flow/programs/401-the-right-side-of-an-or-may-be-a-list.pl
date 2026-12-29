# the right side of an or may be a list
use v5.44;
my $f = @ARGV;
my @l = $f || ( 1, [] );
my ( $one, $two ) = @l;
#: $one  Int
#~ $two  ArrayRef | Undef
my ($count) = @ARGV || ( {}, 1 );
#~ $count  HashRef | Int
