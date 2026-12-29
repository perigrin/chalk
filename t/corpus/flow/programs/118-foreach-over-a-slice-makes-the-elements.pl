# foreach over a slice makes the elements
use v5.44;
my %h;
for my $e (@h{qw(a b)}) { }
my ($first) = values %h;
#: $first  Undef
