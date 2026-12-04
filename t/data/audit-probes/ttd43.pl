use v5.38; use experimental 'class'; class P { method m { 1 } } my $r = eval { P::m("P"); 1 }; say $r ? "ok" : "died";
