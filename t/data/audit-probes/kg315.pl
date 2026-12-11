use v5.42; use experimental 'class'; sub h { $_[0] .= '!' } sub g { goto &h } class P { field $n = 'ab'; method m { for my $e ($n) { main::g($e); print "[$e $n]" } $n } } print P->new->m, "\n";
