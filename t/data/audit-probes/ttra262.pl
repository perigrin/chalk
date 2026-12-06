my %h = (a => 1); sub c { $h{a} = 9; "c" } my $f = sub { (values %h, c()) }; print join(",", $f->()), "\n";
