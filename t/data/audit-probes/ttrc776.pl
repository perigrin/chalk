my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my $s = ($1) . c(); print "$s\n";
