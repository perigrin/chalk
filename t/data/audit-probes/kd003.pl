my %h = (a => "x\n", b => "y\n"); chomp(my ($x, $y) = ($h{a}, $h{b})); print "$x|$y|$h{a}|$h{b}";
