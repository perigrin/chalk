my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } my %t = (v => ${$w[0]}, w => c()); print $t{v} // "u", "\n";
