# an array before other arguments moves them
use v5.44;
my @pair = (1, 2);
sub show ($list, $label, $rest = undef) { return $label }
#! @pair  List[Scalar]
my $got = show(@pair, 'label');
