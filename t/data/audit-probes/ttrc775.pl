my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } print $1, c(), "\n";
