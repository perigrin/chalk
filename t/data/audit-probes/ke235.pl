use v5.38; use experimental 'class'; class P { field @a = ('ab', 'cd'); method m { for my $i (0 .. $#a) { $a[$i] =~ tr/a-z/A-Z/; print "@a " } } } P->new->m; print "\n";
