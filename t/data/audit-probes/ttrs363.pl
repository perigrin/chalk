eval { die "ab\n" }; my $n = chomp(my $e = $@); print "<$e>$n\n";
