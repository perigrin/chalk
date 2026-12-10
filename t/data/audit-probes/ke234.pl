use v5.38; use experimental 'class'; class P { field @a :reader = ('ab', 'cd'); method m { $_ =~ tr/a-z/A-Z/ for @a; scalar $self->a } } print P->new->m, "\n";
