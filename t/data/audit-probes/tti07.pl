my $s = ""; my $n = 0; for my $i (1..3) { if ($n++ < 4 && $i == 2) { $s .= "r"; redo } $s .= $i } print "$s\n";
