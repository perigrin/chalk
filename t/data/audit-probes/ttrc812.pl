my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } my $s = ($x->()) . c(); print "$s\n";
