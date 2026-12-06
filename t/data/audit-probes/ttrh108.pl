my $x = "zz"; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
