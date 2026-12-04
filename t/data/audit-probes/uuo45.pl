my $s = "aab"; my $n = 0; for (1..2) { $s =~ /a/g; $n += pos($s) } print "$n\n";
