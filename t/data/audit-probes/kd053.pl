my %h = (k => 'ab'); my @a = ('cd'); my ($x, $y); for (($x = $h{k}), ($y = $a[0])) { $_ .= 'z' } print "$x $y $h{k} $a[0]\n";
