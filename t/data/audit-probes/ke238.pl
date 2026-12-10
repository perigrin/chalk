use v5.38; use experimental 'class'; class P { field $n = 'ab'; method set { $n = $_[0] } method m { $self->set('cd'); $n } } print P->new->m, "\n";
