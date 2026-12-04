use v5.38; use experimental 'class'; class P { field $x :param; } my $r = eval { P->new; 1 }; say $r ? "ok" : "died";
