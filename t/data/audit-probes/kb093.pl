my $s = 'abc'; my $r = ''; my $i = length $s; while ($i--) { $r .= substr($s, $i, 1) } print "$r\n";
