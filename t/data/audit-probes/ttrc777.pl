my $x = "a"; $x =~ /(a)/; sub c { "z" =~ /(z)/; "c" } my %t = (v => $1, w => c()); print $t{v} // "u", "\n";
