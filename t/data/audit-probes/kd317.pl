my %h = (k => 'ab'); my ($x, $y); for my ($e, $f) (($x = $h{k}), ($y = 'c')) { $e .= 'z'; $f .= 'y' } print "$x $y\n";
