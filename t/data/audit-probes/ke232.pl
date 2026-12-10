use v5.38; use experimental 'class'; class P { field $n :param; ADJUST { chomp $n } method n { $n } } print '[', P->new(n => "ab\n")->n, "]\n";
