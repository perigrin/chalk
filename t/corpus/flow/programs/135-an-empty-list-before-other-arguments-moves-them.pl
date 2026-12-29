# an empty list before other arguments moves them
use v5.44;
sub find { return }
sub show { my ($found, $label) = @_; return $found }
#! find()  List[Scalar]
my $got = show(find(), 'label');
