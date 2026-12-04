my $s = "aab"; my @p; for (1..2) { my $ok = $s =~ /a/g; push @p, "@{[pos($s)]}" } print "@p\n";
