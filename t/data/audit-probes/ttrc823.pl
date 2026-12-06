my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } print ${$w[0]}, c(), "\n";
