my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } print $&, c(), "\n";
