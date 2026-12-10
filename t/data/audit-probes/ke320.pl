sub f { return ('ab', 'cd') } my @o; for my $e (f()) { $e =~ s/./X/; push @o, $e } print "@o\n";
