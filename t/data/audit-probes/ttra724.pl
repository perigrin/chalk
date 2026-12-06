my @x = (1, 2); sub c { $x[1] = 9; "c" } my $t = {k => [grep { 1 } @x, c()]}; print "@{$t->{k}}\n";
