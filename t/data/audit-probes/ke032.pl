use v5.38; use experimental 'class'; class P { field @a = ('ab', 'cd'); method m { for my $e (@a) { $e .= 'z'; print "@a " } "@a" } } print P->new->m, "\n";
