my $n = 1; my $f = sub { $n * 2 }; my $p = $f->(); $n = 5; print $p, $f->(), "\n";
