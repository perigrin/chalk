my $s = "aab"; my @p; for (1..2) { $s =~ /a/g or last; push @p, "<" . pos($s) . ">" } print "@p\n";
