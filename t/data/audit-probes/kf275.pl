sub f { return ('ab', 'cd') } my @s; for my $e (f()) { $e =~ s/./X/; push @s, sub { $e } } print "[", join(',', map { $_->() } @s), "]\n";
