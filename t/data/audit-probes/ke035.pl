use v5.38; use experimental 'class'; class P { field %h = (k => 'ab'); method m { for my $e (values %h) { $e .= 'z'; print "$h{k} " } $h{k} } } print P->new->m, "\n";
