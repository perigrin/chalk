my @x = (1, 2); sub c { $x[1] = 9; "c" } my $t = {k => [@x[0, 1], c()]}; print "@{$t->{k}}\n";
