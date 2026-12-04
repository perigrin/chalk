my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, (pos($s), length $s) } print "@p\n";
