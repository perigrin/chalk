my %h = (k => 'ab'); my ($x, $y); ($x = $y = $h{k}) .= 'z'; print "$x $y $h{k}\n";
