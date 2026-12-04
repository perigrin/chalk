use v5.38; use experimental 'class'; class P { method m { ref $self } } say P->new->m; say ref(P->new); say P->new isa P ? "y" : "n";
