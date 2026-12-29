# a new that dies leaves unset fields to DESTROY
use v5.44;
use experimental 'class';
my $seen;
class Box {
    field $size = 1;
    field $file = main::open_it();
    field $name = 'x';
    method DESTROY { $seen = [ $size, $name ] }
}
sub open_it { die "no\n" if !@ARGV; return 1 }
eval { Box->new };
my $size = $seen->[0];
my $name = $seen->[1];
#~ $name  Int | Str | Undef
