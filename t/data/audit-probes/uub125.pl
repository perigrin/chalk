my ($s, $y) = ("abc", 0); sub g { $_[0] = 9; 0 } g($y = $s . "d"); print "$y\n";
