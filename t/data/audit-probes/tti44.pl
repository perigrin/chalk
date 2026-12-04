my $s = ""; for my $i (1..3) { $s .= $i; } continue { $s .= "," } my $j = 0; while ($j < 3) { next if $j == 1 } continue { $j++; $s .= "c$j" } print "$s\n";
