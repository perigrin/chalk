my $s = "abc"; $s =~ /(a)/; { $s =~ /(b)/; print $1; } print $1, "\n"; sub m2 { "z" =~ /(z)/; $1 } print m2(), $1, "\n"; "q" =~ /(x)/; print $1, "\n";
