my $s = ""; for my $i (1..4) { eval { $s .= "a"; die "skip\n" if $i == 2; $s .= "b"; next if $i == 3; $s .= "c"; 1 } or $s .= "E"; $s .= ";" } print "$s\n";
