use v5.38; use experimental 'class'; class P { field @a = ('ab', 'cd'); method m { for my $e ($a[1]) { $e =~ s/c/C/; print "$a[1] " } "@a" } } print P->new->m, "\n";
