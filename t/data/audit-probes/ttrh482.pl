my $x = undef; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
