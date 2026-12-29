# an empty list after => shifts what follows
use v5.44;
sub find { return }
#! find()  List[Scalar]
my %user = (name => find(), role => 'user', id => 1, 'x');
