my $x = 1.5; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
