my $r = [1, 2]; sub c { $_++ for @$r; "c" } my $t = {k => [@$r, c()]}; print "@{$t->{k}}\n";
