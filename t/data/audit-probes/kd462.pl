use v5.38; use experimental 'class'; class P { field @l = ('ab', 'cd'); method m { s/a/A/ for @l; "@l" } } print P->new->m, "\n";
