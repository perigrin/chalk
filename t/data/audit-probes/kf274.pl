sub f { return ('ab', 'cd') } my @s; for my $e (f()) { push @s, sub { $e } } print "[", join(',', map { $_->() } @s), "]\n";
