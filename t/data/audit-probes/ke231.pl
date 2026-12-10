use v5.38; use experimental 'class'; class P { field $n :param; ADJUST { $n =~ s/^\s+//; $n =~ s/\s+$// } method n { $n } } print '[', P->new(n => ' ab ')->n, "]\n";
