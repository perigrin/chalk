my %h = (a => 1); sub c { $h{a} = 9; "c" } my $t = {k => [values %h, c()]}; print "@{$t->{k}}\n";
