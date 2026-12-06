my $x = 1; sub c { $x = 9; "c" } my $t = {k => [$x, c()]}; print "@{$t->{k}}\n";
