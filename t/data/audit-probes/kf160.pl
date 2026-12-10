use v5.42; use experimental 'class'; class P { field $n = 'ab'; method g { $_[0] .= '!' } method m { for my $e ($n) { $self->g($e); print "[$e $n]" } } } P->new->m; print "\n";
