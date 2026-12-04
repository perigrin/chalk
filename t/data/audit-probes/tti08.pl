my $s = ""; my $i = 0; while (1) { $i++; next if $i % 2; $s .= $i; last if $i >= 6 } print "$s\n";
