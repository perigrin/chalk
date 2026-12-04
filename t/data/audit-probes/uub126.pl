my ($s, $y) = ("abc", "q"); sub g { $_[0] = 9; 0 } g($y .= $s); print "$y\n";
