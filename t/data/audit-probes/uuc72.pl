my $x = 0; $x ||= 5; my $y = 3; $y ||= 5; my $z; $z //= 6; my $w = 0; $w //= 6; my $u = 2; $u &&= 9; my $t = 0; $t &&= 9; print "$x$y$z$w$u$t\n";
