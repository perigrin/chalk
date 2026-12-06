my $r = [1, 2]; sub c { push @$r, 9; "c" } my $t = {k => [@$r, c()]}; print "@{$t->{k}}\n";
