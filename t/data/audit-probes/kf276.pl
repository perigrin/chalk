sub f { return ('ab', 'cd') } my @s; for my $e (f()) { push @s, sub { $e }; $e =~ s/./X/ } print "[", join(',', map { $_->() } @s), "]\n";
