my $x = "abc"; my $y = "x" . $x . "y" . $x x 2 . "z"; my $z = join("", $x, "-", $x); $y .= $z; $y .= "!" x 3; my $l = length $y; print "$y $l\n";
