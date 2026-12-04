my $i = 0; my $s = ""; do { $s .= $i++ } while ($i < 3); do { $s .= "u" . $i-- } until $i <= 1; print "$s\n";
