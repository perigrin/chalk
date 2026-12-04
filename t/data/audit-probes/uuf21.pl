use v5.38; use experimental 'class'; class P { field $x :param; } my $r = eval { P->new(); 1 } ? "ok" : "died"; say $r; my $q = eval { P->new(x => 1, zz => 2); 1 } ? "ok" : "died"; say $q;
