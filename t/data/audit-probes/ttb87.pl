my $s = "aab"; my $n = 0; for (1..3) { $s =~ /a/g and $n++ } print "$n", pos($s) // "u", "\n";
