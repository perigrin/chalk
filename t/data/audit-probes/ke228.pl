use v5.38; use experimental 'class'; class P { field $n :reader = 'ab'; method m { $n =~ tr/a-z/A-Z/; $self->n } } print P->new->m, "\n";
