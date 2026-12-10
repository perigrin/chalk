use v5.38; use experimental 'class'; class P { field $n :reader :param = 'ab'; method m { $n =~ s/a/A/; ($n) = ($n =~ /(.)/); $self->n } } print P->new(n => 'ab')->m, "\n";
