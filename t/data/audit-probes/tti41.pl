my $i = 0; my $s = ""; while ($i < 3) { my $j = 0; while ($j < 3) { $j++; next if $j == 2; $s .= "$i$j " } $i++ } print "$s\n";
