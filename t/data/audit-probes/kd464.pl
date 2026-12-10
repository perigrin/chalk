use v5.38; use experimental 'class'; class P { field @l = ('ab'); method m { $l[0] =~ s/a/A/; $l[0] } } print P->new->m, "\n";
