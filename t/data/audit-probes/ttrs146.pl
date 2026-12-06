sub three { 3 } my $f = sub { do { (1, three()) } }; print join(",", $f->()), "\n";
