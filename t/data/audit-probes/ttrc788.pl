my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my $s = ($&) . c(); print "$s\n";
