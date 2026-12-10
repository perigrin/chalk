my @a = ('ab', 'cd'); for my $e (reverse @a) { undef $e } print "[", join(',', map { $_ // 'u' } @a), "]\n";
