sub c1 { my $x = shift; if ($x) { my $y = $x * 2; $y } else { () } } my @l = (c1(1), c1(0), c1(2)); my $s = c1(0); print "@l", defined $s ? "d" : "u", "\n";
