sub f { return ('ab') } my %o; for my $e (f()) { $e =~ s/a/A/; $o{$e} = 1 } print join(',', keys %o), "\n";
