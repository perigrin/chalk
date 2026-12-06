my $x = 1; sub c { $x = 9; "c" } print "@{[ $x, c() ]}\n";
