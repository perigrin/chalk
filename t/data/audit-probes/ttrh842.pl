our $x; local $x; my $v = ($x++, $x++)[0]; print $v // "u", "\n";
