my @a = ('ab'); my @r = \(my ($x, $y) = ($a[0], 'cd')); ${ $r[0] } .= 'z'; print "$x $y $a[0]\n";
