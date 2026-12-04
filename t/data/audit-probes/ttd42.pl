use v5.38; use experimental 'class'; class P { field $x :param; } my $r = eval { P->new(x => 1, z => 2); 1 }; say $r ? "ok" : "died";
