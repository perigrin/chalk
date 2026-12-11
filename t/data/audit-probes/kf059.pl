use v5.42; use experimental 'class'; sub g { $_[0] .= '!' } class P { field $n = 'ab'; method m { for my $e ($n) { main::g($e); print "[$e $n]" } $n } } print P->new->m, "\n";
