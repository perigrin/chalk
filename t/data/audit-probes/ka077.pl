use v5.36; sub one($x) { $x } my $r = eval { one(1, 2); 1 }; say defined $r ? "ok" : "died";
