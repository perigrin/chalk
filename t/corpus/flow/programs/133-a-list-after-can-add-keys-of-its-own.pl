# a list after => can add keys of its own
use v5.44;
sub param { my @v = ('x', 'role', 'admin'); return @v }
#! param()  List[Scalar]
my %user = (role => 'user', name => param());
#~ $user{role}  Str | Undef
