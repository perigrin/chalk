my %seen; my $u = sub { !$seen{ $_[0] }++ }; print join(',', grep { $u->($_) } qw(a b a c b)), "\n";
