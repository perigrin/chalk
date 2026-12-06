use v5.38; use experimental 'class'; class P { method m { (__CLASS__)->new } } say ref(P->new->m);
