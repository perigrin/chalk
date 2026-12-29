# a list after one that may end early
# runs: | 1
use v5.44;
sub part { return if !@ARGV; my @more = map { {} } 1 .. $ARGV[0]; return ( [], @more ) }
my @l = ( part(), 'end' );
#: @l  List[ArrayRef | Str?, HashRef | Str...]
my $first = shift @l;
#~ $first  ArrayRef | Str | Undef
