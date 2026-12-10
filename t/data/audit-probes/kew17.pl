sub f { return ('ab', 'cd') } my @o; for my $e (f()) { $e =~ tr/a-z/A-Z/; push @o, $e } print "@o\n";
