my $x = 1; my $s = "$x${\($x++)}$x"; print "$s\n"; my $t = $x . $x++ . $x; print "$t\n";
