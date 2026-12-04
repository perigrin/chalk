my $s = ""; for my $i (1..3) { for my $j ($i..3) { $s .= $i * $j; $s .= $j == 3 ? ";" : "," } } print "$s\n";
