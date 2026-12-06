my $x = "0x10"; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
