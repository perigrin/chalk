use v5.38; use experimental 'class'; class P { field %h = (k => 'ab'); method m { $h{k} =~ tr/a/A/; $h{k} } } print P->new->m, "\n";
