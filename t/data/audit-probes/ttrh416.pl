my $x = "ab-c"; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
