sub f { return ('ab') } my @o; for my $e (f()) { $e =~ s/a/A/; push @o, $e } print "@o\n";
