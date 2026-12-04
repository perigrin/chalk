my $s = ""; for my $i (1..3) { eval { next if $i == 2; $s .= "a$i"; 1 } or do { $s .= "e" }; $s .= "b$i" } print "$s\n";
