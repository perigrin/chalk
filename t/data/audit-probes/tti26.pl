my $x = 0; $x ||= 5; $x &&= $x + 1; $x //= 9; my $y; $y //= $x; $y ||= 0; my $z = $x && $y; my $w = $x || die; my $v = 0 || "" || "0" || "last"; print "$x$y$z$w$v\n";
