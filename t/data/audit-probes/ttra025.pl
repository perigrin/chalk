my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my $t = {k => [@$r, c()]}; print "@{$t->{k}}\n";
