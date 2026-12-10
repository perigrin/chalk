my %h = (k => 'ab'); my ($x, $y) = ($h{k}) x 2; $x .= 'z'; print "$x $y $h{k}\n";
