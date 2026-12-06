my $x = "1e2"; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
