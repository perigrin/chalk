my $x = "inf"; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
