my $s = "aab"; my @p; while ($s =~ /a/g) { push @p, "p" . pos($s) } print "@p\n";
