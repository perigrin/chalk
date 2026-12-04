my ($x, $y) = (4, 0); my %h = (a => ($y = $x + 1), b => ($y = 7)); print "$h{a}$h{b}\n";
