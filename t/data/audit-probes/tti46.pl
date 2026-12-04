my $s = ""; for my $i (1..3) { { next if $i == 2; $s .= "a$i" } $s .= "b$i" } print "$s\n";
