use v5.38; use experimental 'class'; class P { field @w = ('ab', 'cd'); method m { my @o; for my $e ($self->w) { $e =~ s/./X/; push @o, $e } "@o @w" } method w { @w } } print P->new->m, "\n";
